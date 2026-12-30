import {narrate,warmup} from './narrate.mjs'
import {buildSummary} from './summary.mjs'
import fs from 'node:fs'
import path from 'node:path'
import {pipeline} from 'node:stream'
const rootFile='.state/video-root.txt'
let cache
const summaries=new Map()
function entries(dir){
 return fs.readdirSync(dir,{withFileTypes:true}).filter(e=>!e.isSymbolicLink()).sort((a,b)=>a.name.localeCompare(b.name,'en',{numeric:true}))
}
export function indexCourse(root){
 const items=[], files=new Map()
 for(const d of entries(root)){
  const ch=d.name.match(/^(\d+)\.\s*/)
  if(!ch||!d.isDirectory())continue
  const dir=path.join(root,d.name), list=entries(dir).filter(e=>e.isFile())
  for(const f of list){
   const m=f.name.match(/^(\d+)\.\s*(.+)\.mp4$/i)
   if(!m)continue
   const id=[ch[1],m[1]].map(x=>x.padStart(2,'0')).join('.')
   const subs=[]
   for(const lang of ['vi','en']){
    const sub=list.find(x=>x.name.toLowerCase()===f.name.slice(0,-4).toLowerCase()+'_'+lang+'.srt')
    if(sub){subs.push(lang);files.set(id+'/'+lang,path.join(dir,sub.name))}
   }
   files.set(id,path.join(dir,f.name))
   items.push({id,chapter:d.name,title:m[2],subs})
  }
 }
 return {items,files}
}
function parseSrtCues(file){
 if(!file||!fs.existsSync(file))return []
 const toSec=t=>{const [h,m,s]=t.replace(',','.').split(':');return (+h)*3600+(+m)*60+(+s)}
 return fs.readFileSync(file,'utf8').replace(/^\uFEFF/,'').replace(/\r/g,'').split(/\n\s*\n/).filter(b=>b.includes('-->')).map((b,n)=>{
  const lines=b.split('\n'),ti=lines.findIndex(l=>l.includes('-->'))
  const [a,c]=lines[ti].split('-->').map(x=>x.trim().split(' ')[0])
  const t=lines.slice(ti+1).join(' ').replace(/<[^>]*>/g,'').replace(/\s+/g,' ').trim()
  return {n,s:toSec(a),e:toSec(c),t}
 }).filter(x=>x.t&&Number.isFinite(x.s)&&Number.isFinite(x.e))
}
export function media(req,res){
 try{
  if(!cache){
   try{
    cache=indexCourse(fs.readFileSync(rootFile,'utf8').trim())
    const historyFile='.state/video-history.json'
    if(fs.existsSync(historyFile)){
     const history=JSON.parse(fs.readFileSync(historyFile,'utf8'))
     for(const [id,value] of Object.entries(history)){
      const row=cache.items.find(x=>x.id===id&&x.title===value.title)
      if(row)row.vlc={seconds:value.seconds,rank:Object.keys(history).indexOf(id)}
     }
    }
   }catch{cache={items:[],files:new Map()}}
  }
  if(req.url==='/video/drive'){
   warmup()
   const file=fs.existsSync('.state/cka-drive.json')?'.state/cka-drive.json':'cka-drive.json'
   const data=fs.existsSync(file)?JSON.parse(fs.readFileSync(file,'utf8')):{items:[]}
   return res.writeHead(200,{'Content-Type':'application/json; charset=utf-8'}).end(JSON.stringify(data.items))
  }
  const cueMatch=/^\/video\/cues\/(\d{2}\.\d{2})$/.exec(req.url)
  if(cueMatch){
   const id=cueMatch[1]
   const vi=parseSrtCues(cache.files.get(id+'/vi'))
   const en=parseSrtCues(cache.files.get(id+'/en'))
   if(!vi.length&&!en.length)return res.writeHead(404).end()
   const duration=Math.max(vi.at(-1)?.e||0,en.at(-1)?.e||0)
   return res.writeHead(200,{'Content-Type':'application/json; charset=utf-8'}).end(JSON.stringify({vi,en,duration}))
  }

  if(req.url==='/video'){
   warmup()
   res.writeHead(200,{'Content-Type':'application/json; charset=utf-8'})
   return res.end(JSON.stringify(cache.items))
  }
  const sumMatch=/^\/video\/summary\/(\d{2}\.\d{2})$/.exec(req.url)
  if(sumMatch){
   const id=sumMatch[1]
   if(!summaries.has(id)){
    const item=cache.items.find(x=>x.id===id)
    if(!item)return res.writeHead(404).end()
    summaries.set(id,buildSummary(item,cache.files.get(id+'/vi'),cache.files.get(id+'/en')))
   }
   res.writeHead(200,{'Content-Type':'application/json; charset=utf-8'})
   return res.end(JSON.stringify(summaries.get(id)))
  }
  const speech=/^\/video\/speech\/(\d{2}\.\d{2})\/(\d{1,5})(?:\/(trucly|thuydung|haidang|soft|base))?(\?.*)?$/.exec(req.url)
  if(speech)return narrate(res,cache.files.get(speech[1]+'/vi'),speech[1],Number(speech[2]),speech[3]||'trucly',!!speech[4]?.includes('prio=1'))
  const key=req.url.slice(7),file=cache.files.get(key)
  if(!file||!fs.lstatSync(file).isFile())return res.writeHead(404).end()
  if(key.includes('/')){
   const vtt=fs.readFileSync(file,'utf8').replace(/^\uFEFF/,'').replace(/\r/g,'').replace(/(\d\d:\d\d:\d\d),(\d{3})/g,'$1.$2')
   return res.writeHead(200,{'Content-Type':'text/vtt; charset=utf-8'}).end('WEBVTT\n\n'+vtt+'\n\n')
  }
  const n=fs.statSync(file).size,r=req.headers.range
  let start=0,end=n-1
  if(r){
   const m=/^bytes=(\d*)-(\d*)$/.exec(r)
   if(m){
    start=m[1]?Number(m[1]):Math.max(0,n-Number(m[2]))
    if(m[1]&&m[2])end=Math.min(end,Number(m[2]))
   }
   if(!m||start>end)return res.writeHead(416,{'Content-Range':'bytes */'+n}).end()
   res.setHeader('Content-Range','bytes '+start+'-'+end+'/'+n)
  }
  res.writeHead(r?206:200,{'Content-Type':'video/mp4','Accept-Ranges':'bytes','Content-Length':end-start+1})
  if(req.method==='HEAD')return res.end()
  pipeline(fs.createReadStream(file,{start,end}),res,()=>{})
 }catch{cache=null;res.writeHead(503).end()}
}
