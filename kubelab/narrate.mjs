import {spawn} from 'node:child_process'
import {createInterface} from 'node:readline'
import fs from 'node:fs'
const python='.state/speech/Scripts/python.exe'
const pending=[], audio=new Map(), lines=new Map()
let worker,busy=false,timer
function pump(){
 if(busy)return
 clearTimeout(timer)
 while(pending.length&&pending[0].res.destroyed)pending.shift()
 if(!pending.length){
  if(worker)timer=setTimeout(()=>worker?.stdin.end(),180000).unref()
  return
 }
 if(!worker){
  const child=worker=spawn(python,['-u','narrate.py'],{windowsHide:true,stdio:['pipe','pipe','ignore']})
  function failed(){
   if(child!==worker)return
   worker=null;busy=false;clearTimeout(timer)
   for(const {res} of pending.splice(0))if(!res.destroyed)res.writeHead(503).end()
  }
  child.on('error',failed);child.on('exit',failed);child.stdin.on('error',failed)
  createInterface({input:child.stdout}).on('line',line=>{
   if(worker!==child||!busy)return
   const {key,res}=pending.shift()
   const wav=Buffer.from(line,'base64')
   if(wav.length>44){
    audio.set(key,wav)
    if(audio.size>32)audio.delete(audio.keys().next().value)
    if(!res.destroyed)send(res,wav)
   }else if(!res.destroyed)res.writeHead(503).end()
   busy=false;pump()
  })
 }
 busy=true
 timer=setTimeout(()=>worker?.kill(),30000).unref()
 worker.stdin.write(JSON.stringify(pending[0].text)+'\n')
}
function send(res,wav){
 res.writeHead(200,{'Content-Type':'audio/wav','Content-Length':wav.length})
 res.end(wav)
}
export function narrate(res,file,id,index){
 if(!file||!fs.existsSync(python))return res.writeHead(404).end()
 const key=id+'/'+index
 if(audio.has(key))return send(res,audio.get(key))
 if(!lines.has(id)){
  const blocks=fs.readFileSync(file,'utf8').replace(/\r/g,'').split(/\n\s*\n/)
  lines.set(id,blocks.filter(b=>b.includes('-->')).map(b=>b.slice(b.indexOf('-->')).split('\n').slice(1).join(' ').replace(/<[^>]*>/g,'').trim()))
 }
 const text=lines.get(id)[index]
 if(!text||text.length>600)return res.writeHead(404).end()
 if(pending.length>=16)return res.writeHead(429).end()
 pending.push({key,text,res});pump()
}
