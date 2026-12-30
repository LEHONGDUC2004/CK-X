import {media} from './video.mjs'
import {drills,drillReady} from './drills.mjs'
import {multiAction,multiSocket} from './multi-api.mjs'
import http from 'node:http'
import fs from 'node:fs'
import {spawn} from 'node:child_process'
import {setTimeout as sleep} from 'node:timers/promises'
import {randomBytes} from 'node:crypto'
import {WebSocketServer} from 'ws'
import {prepare,snapshot,terminal,cluster} from './engine.mjs'
import {labs,checkLab} from './lessons.mjs'
import {tasks,grade} from './tasks.mjs'
const host='127.0.0.1:8871',origin='http://'+host
fs.mkdirSync('.state',{recursive:true})
const existing=process.argv.includes('--resume')&&fs.existsSync('.state/key')?fs.readFileSync('.state/key','utf8').trim():''
const token=/^[a-f0-9]{64}$/.test(existing)?existing:randomBytes(32).toString('hex')
const path='.state/progress.json'
const state=fs.existsSync(path)?JSON.parse(fs.readFileSync(path)):{done:[],lesson:0,exam:null,history:[]}
function save(){fs.writeFileSync(path+'.tmp',JSON.stringify(state));fs.renameSync(path+'.tmp',path)}
let status='Đang kết nối Kubernetes', busy=false, retry=0
const sockets=new WebSocketServer({noServer:true,maxPayload:65536,perMessageDeflate:false})
const closeAll=()=>sockets.clients.forEach(ws=>ws.close(1000,'mode'))
async function boot(){
 status='Đang kết nối Kubernetes'
 try{
  await cluster()
  await prepare('cka-study')
  if(state.exam)await prepare('cka-mock')
  status='ready'
 }catch(e){console.error(e.message);status='Chưa kết nối được cụm. Kiểm tra Docker Desktop rồi bấm Thử lại.'}
}
const publicLabs=labs.map(({verify,index,why,...l})=>l)
const publicTasks=tasks.map(({check,solution,...t})=>t)
function payload(){return {...state,status,now:Date.now(),labs:publicLabs,tasks:publicTasks}}
async function finish(){
 if(!state.exam)return
 closeAll()
 const scores=grade(await snapshot('cka-mock'),'cka-mock')
 const attempt={...state.exam,submitted:Math.min(Date.now(),state.exam.end),scores,score:scores.reduce((a,s)=>a+s.score,0)}
 state.history.unshift(attempt);state.exam=null;save()
 return attempt
}
const expired=()=>state.exam&&Date.now()>=state.exam.end
setInterval(async()=>{
 if(expired()&&!busy&&status==='ready'&&Date.now()>retry){
  busy=true
  try{await finish()}catch(e){console.error(e.message);retry=Date.now()+10000}finally{busy=false}
 }
},1000)
const files={'/cka-logo.svg':['public/cka-logo.svg','image/svg+xml'],'/favicon.ico':['kubelab.ico','image/x-icon'],'/eng-term.js':['public/eng-term.js','application/javascript'],'/video.js':['public/video.js','application/javascript'],'/drills':['public/drills.html','text/html'],'/drills.js':['public/drills.js','application/javascript'],'/drills.css':['public/drills.css','text/css'],'/kubeadm':['public/kubeadm.html','text/html'],'/multi.js':['public/multi.js','application/javascript'],'/multi.css':['public/multi.css','text/css'],'/notes.js':['public/notes.js','application/javascript'],'/':['public/index.html','text/html'],'/ui.css':['public/ui.css','text/css'],'/ui.js':['public/ui.js','application/javascript'],'/icons.js':['node_modules/lucide/dist/umd/lucide.min.js','application/javascript'],'/xterm.css':['node_modules/@xterm/xterm/css/xterm.css','text/css'],'/xterm.js':['node_modules/@xterm/xterm/lib/xterm.js','application/javascript'],'/fit.js':['node_modules/@xterm/addon-fit/lib/addon-fit.js','application/javascript']}
function auth(req){return req.headers.cookie?.split('; ').includes('cka_session='+token)}
async function probeRescue(){
 try{
  const r=await fetch('http://127.0.0.1:8873/',{signal:AbortSignal.timeout(1000)})
  return r.ok
 }catch{return false}
}
async function ensureRescue(){
 if(!await probeRescue()){
  const out=fs.openSync('.state/rescue-server.log','a')
  const err=fs.openSync('.state/rescue-errors.log','a')
  const child=spawn(process.execPath,['rescue-server.mjs'],{cwd:process.cwd(),detached:true,windowsHide:true,stdio:['ignore',out,err]})
  child.unref()
  fs.writeFileSync('.state/rescue-server.pid',String(child.pid))
  for(let i=0;i<20;i++){
   await sleep(300)
   if(await probeRescue()&&fs.existsSync('.state/rescue-key'))break
  }
 }
 if(!await probeRescue()||!fs.existsSync('.state/rescue-key'))throw Error('Chưa bật được 12 Bài Chuyên Sâu (:8873). Kiểm tra Docker Desktop.')
 const rk=fs.readFileSync('.state/rescue-key','utf8').trim()
 if(!/^[a-f0-9]{64}$/.test(rk))throw Error('Thiếu khóa phiên của 12 Bài Chuyên Sâu.')
 return {url:'http://127.0.0.1:8873/#'+rk}
}
async function command(action,d){
 if(['resume','pause','rebuild','nodes-info','nodes-check','nodes-go'].includes(action)){
  if(state.exam)throw Error('Đang thi thử. Nộp bài rồi mở lại khu vực kubeadm.')
  return multiAction(action,d)
 }
 if(action==='retry'){await boot();return payload()}
 if(status!=='ready')throw Error('Cụm chưa sẵn sàng')
 if(expired()){await finish();return payload()}
 if(action.startsWith('drill-')&&!state.exam)return drills(action.slice(6),d,()=>{for(const ws of sockets.clients)if(ws.drill)ws.close()})
 if(action==='start'&&!state.exam){
  closeAll()
  await prepare('cka-mock',true)
  state.exam={start:Date.now(),end:Date.now()+7200000,index:0,marked:[],flags:[]}
 }else if(action==='submit'&&state.exam){await finish()}
 else if(action==='practice'&&!state.exam){
  if(!Number.isInteger(d.i)||!labs[d.i])throw Error('Bài không hợp lệ')
  state.lesson=d.i
 }else if(action==='mark'&&state.exam){
  const e=state.exam
  if(!Number.isInteger(d.i)||!tasks[d.i])throw Error('Câu không hợp lệ')
  e.index=d.i
  if(['marked','flags'].includes(d.key)){const a=e[d.key];if(a.includes(d.i))a.splice(a.indexOf(d.i),1);else a.push(d.i)}
 }else if(action==='check'&&!state.exam){
  const i=state.lesson,l=labs[i]
  if(d.i!==i)throw Error('Bài đã đổi, hãy tải lại trang.')
  const ok=await checkLab(i)
  if(!ok)return {message:l.hint,ok:false}
  if(d.answer!==l.index)return {message:'Thực hành đã đạt. '+(d.answer===null?'Chọn một câu trả lời để hoàn thành.':'Xem lại câu hỏi nhanh. '+l.why),ok:false}
  if(!state.done.includes(i))state.done.push(i)
  save();return {message:l.why,done:state.done,ok:true}
 }else if(action==='solutions'&&!state.exam&&state.history.length)return {solutions:tasks.map(t=>t.solution)}
 else if(action==='reset'&&!state.exam){
  closeAll();await prepare('cka-study',true);state.done=[];state.lesson=0
 }else throw Error('Phiên đã thay đổi, hãy tải lại trang.')
 save();return payload()
}
const server=http.createServer(async(req,res)=>{
 const send=(code,obj)=>{res.writeHead(code,{'Content-Type':'application/json; charset=utf-8'});res.end(JSON.stringify(obj))}
 res.setHeader('Cache-Control','no-store')
 res.setHeader('X-Frame-Options','DENY')
 res.setHeader('X-Content-Type-Options','nosniff')
 res.setHeader('Referrer-Policy','no-referrer')
 res.setHeader('Content-Security-Policy',"default-src 'self'; frame-src https://drive.google.com; img-src 'self' data:; object-src 'none'; frame-ancestors 'none'; style-src 'self' 'unsafe-inline'; connect-src 'self' ws://"+host+"; base-uri 'none'")
 if(req.headers.host!==host)return send(403,{error:'Host'})
 if((req.method==='GET'||req.method==='HEAD')&&(req.url==='/video'||req.url.startsWith('/video/'))){
  if(!auth(req)||state.exam||req.headers['sec-fetch-site']==='cross-site')return res.writeHead(403).end()
  res.setHeader('Cross-Origin-Resource-Policy','same-origin')
  return media(req,res)
 }
 if(req.method==='GET'&&Object.hasOwn(files,req.url)){
  const [p,m]=files[req.url];res.setHeader('Content-Type',m+'; charset=utf-8');return fs.createReadStream(p).pipe(res)
 }
 if(req.method==='GET'&&req.url==='/state'&&auth(req))return send(200,payload())
 if(req.method!=='POST'||req.headers.origin!==origin||req.headers['content-type']!=='application/json')return send(401,{error:'Mở ứng dụng bằng tệp Mo CKA Lab.cmd'})
 let d
 try{let raw='';for await(const part of req){raw+=part;if(raw.length>2048)throw Error()}d=JSON.parse(raw)}catch{return send(400,{error:'Yêu cầu không hợp lệ'})}
 if(req.url==='/login'&&d?.key===token){
  res.setHeader('Set-Cookie','cka_session='+token+'; Path=/; HttpOnly; SameSite=Strict')
  return send(200,{ok:true})
 }
 if(req.url==='/open-rescue'){
  if(!auth(req))return send(401,{error:'Mở lại bằng Mo CKA Lab.cmd'})
  try{return send(200,await ensureRescue())}catch(e){return send(503,{error:e.message})}
 }
 if(!auth(req))return send(401,{error:'Mở lại bằng Mo CKA Lab.cmd'})
 if(busy)return send(409,{error:'Đang xử lý, đợi một chút rồi thử lại.'})
 busy=true
 try{send(200,await command(req.url.slice(1),d))}catch(e){
  console.error(e.message);send(400,{error:e.message.length<72?e.message:'Không đọc được trạng thái Kubernetes. Kiểm tra Docker và thử lại.'})
 }finally{busy=false}
})
server.on('upgrade',(req,socket,head)=>{
 if(req.url.startsWith('/kadm/')){
  if(req.headers.host!==host||req.headers.origin!==origin||!auth(req)||state.exam)return socket.destroy()
  return sockets.handleUpgrade(req,socket,head,ws=>multiSocket(req.url.slice(6),ws))
 }
 const drill=req.url==='/shell/cka-drills'&&!state.exam&&drillReady()
 if(req.headers.host!==host||req.headers.origin!==origin||!auth(req)||status!=='ready'||expired()||!drill&&req.url!=='/shell/'+(state.exam?'cka-mock':'cka-study'))return socket.destroy()
 sockets.handleUpgrade(req,socket,head,ws=>{
  const session=state.exam?.start
  ws.drill=!!drill
  const p=terminal(drill?'cka-drills':session?'cka-mock':'cka-study')
  p.stdin.on('error',()=>ws.close())
  p.stdout.on('data',buf=>{if(ws.readyState===1)ws.send(buf)})
  p.stderr.on('data',buf=>{if(ws.readyState===1)ws.send(buf)})
  ws.on('message',chunk=>{
   if(expired()||session!==state.exam?.start)return ws.close()
   try{
    let {data,cols,rows}=JSON.parse(chunk.toString())
    if(typeof data==='string')p.stdin.write(JSON.stringify({data})+'\n')
    else if(Number.isInteger(cols)&&Number.isInteger(rows)&&cols>0&&cols<=600&&rows>0&&rows<=300)p.stdin.write(JSON.stringify({cols,rows})+'\n')
   }catch{ws.close()}
  })
  ws.on('close',()=>{p.stdin.end();setTimeout(()=>{if(p.exitCode===null)p.kill()},2000).unref()})
  ws.on('error',()=>ws.close())
  p.on('close',()=>ws.close())
 })
})
server.listen(8871,'127.0.0.1',()=>{
 fs.writeFileSync('.state/key',token,{mode:0o600})
 console.log('CKA Lab '+origin);boot()
})
