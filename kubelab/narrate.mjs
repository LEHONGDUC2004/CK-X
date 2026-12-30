import {spawn} from 'node:child_process'
import {createInterface} from 'node:readline'
import fs from 'node:fs'
import path from 'node:path'

const python='.state/speech/Scripts/python.exe'
const cacheDir='.state/speech/cache/v2'
const pending=[], activeJobs=new Map(), audio=new Map(), lines=new Map()
let worker,busy=false,timer,warmed=false

function cachePath(style,id,index){
 return path.join(cacheDir,style,id+'_'+index+'.wav')
}

function readDisk(style,id,index){
 try{
  const p=cachePath(style,id,index)
  if(fs.existsSync(p)){
   const buf=fs.readFileSync(p)
   if(buf.length>44)return buf
  }
 }catch{}
 return null
}

function writeDisk(style,id,index,wav){
 try{
  const dir=path.join(cacheDir,style)
  fs.mkdirSync(dir,{recursive:true})
  const p=path.join(dir,id+'_'+index+'.wav')
  fs.writeFileSync(p+'.tmp',wav)
  fs.renameSync(p+'.tmp',p)
 }catch{}
}

function remember(key,wav){
 audio.set(key,wav)
 if(audio.size>256)audio.delete(audio.keys().next().value)
}

function send(res,wav){
 if(res.destroyed)return
 res.writeHead(200,{'Content-Type':'audio/wav','Content-Length':wav.length,'Cache-Control':'private, max-age=86400'})
 res.end(wav)
}

function dropDead(){
 for(let i=pending.length-1;i>=0;i--){
  const job=pending[i]
  if(job.style==='warmup'||job.bg)continue
  job.waiters=job.waiters.filter(r=>!r.destroyed)
  if(!job.waiters.length){
   activeJobs.delete(job.key)
   pending.splice(i,1)
  }
 }
}

function ensureWorker(){
 if(worker)return
 const child=worker=spawn(python,['-u','narrate.py'],{windowsHide:true,stdio:['pipe','pipe','ignore']})
 function failed(){
  if(child!==worker)return
  worker=null;busy=false;warmed=false;clearTimeout(timer)
  for(const job of pending.splice(0)){
   activeJobs.delete(job.key)
   for(const res of job.waiters)if(!res.destroyed)res.writeHead(503).end()
  }
 }
 child.on('error',failed);child.on('exit',failed);child.stdin.on('error',failed)
 createInterface({input:child.stdout}).on('line',line=>{
  if(worker!==child||!busy)return
  const job=pending.shift()
  if(job)activeJobs.delete(job.key)
  if(job?.style==='warmup'){
   warmed=true
  }else if(job){
   const wav=Buffer.from(line,'base64')
   if(wav.length>44){
    warmed=true
    remember(job.key,wav)
    writeDisk(job.style,job.id,job.index,wav)
    for(const res of job.waiters)send(res,wav)
   }else{
    for(const res of job.waiters)if(!res.destroyed)res.writeHead(503).end()
   }
  }
  busy=false;pump()
 })
}

function pump(){
 if(busy)return
 clearTimeout(timer)
 dropDead()
 if(!pending.length){
  // Keep VieNeu warm in memory for 30 minutes while studying.
  if(worker)timer=setTimeout(()=>worker?.stdin.end(),1800000).unref()
  return
 }
 ensureWorker()
 busy=true
 const job=pending[0]
 const limit=warmed?45000:90000
 timer=setTimeout(()=>worker?.kill(),limit).unref()
 worker.stdin.write(JSON.stringify([job.style,job.text])+'\n')
}

export function warmup(){
 if(warmed||worker||!fs.existsSync(python))return
 if(activeJobs.has('warmup'))return
 const job={key:'warmup',style:'warmup',text:'',waiters:[]}
 activeJobs.set('warmup',job)
 pending.push(job)
 pump()
}

function queueBg(style,id,index){
 const arr=lines.get(id)
 if(!arr||index<0||index>=arr.length)return
 const key=style+'/'+id+'/'+index
 if(audio.has(key)||activeJobs.has(key)||readDisk(style,id,index))return
 const text=arr[index]
 if(!text||text.length>600)return
 if(pending.length>=16)return
 const job={key,style,id,index,text,waiters:[],bg:true}
 activeJobs.set(key,job)
 pending.push(job)
 pump()
}

export function narrate(res,file,id,index,style,prio=false){
 if(!file||!fs.existsSync(python))return res.writeHead(404).end()
 if(!lines.has(id)){
  const blocks=fs.readFileSync(file,'utf8').replace(/\r/g,'').split(/\n\s*\n/)
  lines.set(id,blocks.filter(b=>b.includes('-->')).map(b=>b.slice(b.indexOf('-->')).split('\n').slice(1).join(' ').replace(/<[^>]*>/g,'').trim()))
 }
 const key=style+'/'+id+'/'+index
 if(audio.has(key)){
  send(res,audio.get(key))
  queueBg(style,id,index+1);queueBg(style,id,index+2)
  return
 }
 const cached=readDisk(style,id,index)
 if(cached){
  remember(key,cached)
  send(res,cached)
  queueBg(style,id,index+1);queueBg(style,id,index+2)
  return
 }
 const text=lines.get(id)[index]
 if(!text||text.length>600)return res.writeHead(404).end()
 const existing=activeJobs.get(key)
 if(existing){
  existing.bg=false
  existing.waiters.push(res)
  if(prio){
   const idx=pending.indexOf(existing)
   if(idx>1||(idx===1&&!busy)){pending.splice(idx,1);pending.splice(busy?1:0,0,existing)}
  }
  return
 }
 dropDead()
 if(pending.length>=24){
  if(prio){
   const drop=pending.pop()
   if(drop){activeJobs.delete(drop.key);for(const r of drop.waiters)if(!r.destroyed)r.writeHead(429).end()}
  }else return res.writeHead(429).end()
 }
 const job={key,style,id,index,text,waiters:[res]}
 activeJobs.set(key,job)
 if(prio)pending.splice(busy?1:0,0,job)
 else pending.push(job)
 pump()
 if(prio){queueBg(style,id,index+1);queueBg(style,id,index+2)}
}
