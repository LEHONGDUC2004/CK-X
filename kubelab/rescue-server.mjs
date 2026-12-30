import http from 'node:http'
import fs from 'node:fs'
import {randomBytes} from 'node:crypto'
import {WebSocketServer} from 'ws'
import {labs,grade} from './advanced.mjs'
import {inspect,build,remove,sh,name} from './rescue-engine.mjs'
import {attachTerminal} from './nodes.mjs'
const host='127.0.0.1:8873', origin='http://'+host, file='.state/rescue.json'
fs.mkdirSync('.state',{recursive:true})
const existing=process.argv.includes('--resume')&&fs.existsSync('.state/rescue-key')?fs.readFileSync('.state/rescue-key','utf8').trim():''
const key=/^[a-f0-9]{64}$/.test(existing)?existing:randomBytes(32).toString('hex')
let state=fs.existsSync(file)?JSON.parse(fs.readFileSync(file)):{active:0,done:[],node:''}
let status='ready',failure='',grading
function persist(){
 fs.writeFileSync(file+'.tmp',JSON.stringify(state))
 fs.renameSync(file+'.tmp',file)
}
const valid=async()=>{const c=await inspect();return c?.State.Running&&c.Id===state.node}
if(state.active&&!await valid()){state.active=0;persist()}
const ws=new WebSocketServer({noServer:true,maxPayload:65536})
const auth=r=>r.headers.cookie?.split(/; */).includes('cka_rescue='+key)
const files={'/':'public/rescue.html','/cka-logo.svg':'public/cka-logo.svg','/favicon.ico':'kubelab.ico','/eng-term.js':'public/eng-term.js','/rescue.js':'public/rescue.js','/ui.css':'public/ui.css','/drills.css':'public/drills.css','/xterm.css':'node_modules/@xterm/xterm/css/xterm.css','/xterm.js':'node_modules/@xterm/xterm/lib/xterm.js','/fit.js':'node_modules/@xterm/addon-fit/lib/addon-fit.js'}
async function change(lab){
 status='Dọn node thực hành';failure=''
 for(const client of ws.clients)client.terminate()
 state.active=0;state.node='';persist()
 try{
  await grading?.catch(()=>{})
  if(!lab){await remove();return}
  await build(t=>status=t)
  status='Chuẩn bị tình huống · '+lab.title
  await sh(lab.prepare,180000)
  state.node=(await inspect()).Id;state.active=lab.id;persist()
 }catch(e){console.error(status,e.message);failure=status+' gặp lỗi. Hãy dựng lại hoặc kiểm tra Docker Desktop.'}
 finally{status='ready'}
}
const server=http.createServer(async(r,res)=>{
 const send=(code,v)=>{res.writeHead(code,{'Content-Type':'application/json'});res.end(JSON.stringify(v))}
 res.setHeader('Cache-Control','no-store')
 res.setHeader('Content-Security-Policy',"default-src 'self'; object-src 'none'; frame-ancestors 'none'; style-src 'self' 'unsafe-inline'; connect-src 'self' ws://"+host+"; base-uri 'none'")
 if(r.headers.host!==host)return send(403,{})
 try{
  if(r.method==='GET'&&Object.hasOwn(files,r.url)){
   const path=files[r.url]
   const ext=path.split('.').pop()
   res.setHeader('Content-Type',({'js':'application/javascript; charset=utf-8','html':'text/html; charset=utf-8','css':'text/css; charset=utf-8','svg':'image/svg+xml','ico':'image/x-icon'})[ext]||'application/octet-stream')
   return res.end(fs.readFileSync(path))
  }
  if(r.url==='/state'&&auth(r))return send(200,{status,failure})
  if(r.method!=='POST'||r.headers.origin!==origin||r.headers['content-type']!=='application/json')return send(403,{})
  let body=''
  for await(const b of r){body+=b;if(body.length>2048)return send(413,{})}
  const data=JSON.parse(body)
  if(r.url==='/login'&&data.key===key){
   res.setHeader('Set-Cookie','cka_rescue='+key+'; HttpOnly; SameSite=Strict; Path=/')
   return send(200,{})
  }
  if(!auth(r))return send(403,{error:'Mở lại Mo Lab Nang Cao.cmd'})
  if(r.url==='/drill-bank')return send(200,{...state,list:labs.map(({prepare,...l})=>l)})
  if(status!=='ready')return send(409,{error:status})
  const lab=labs.find(l=>l.id===data.id)
  if(!lab||data.node!==state.node)return send(409,{error:'Đã đổi phiên, tải lại trang.'})
  if(r.url==='/drill-verify'&&state.active===lab.id){
   const node=state.node
   grading??=(async()=>{if(!await valid())throw Error('Node stopped');return grade(lab)})().finally(()=>grading=null)
   const checks=await grading
   if(node!==state.node)return send(409,{})
   const result=checks.length===lab.steps.length&&checks.every(Boolean)
   if(result&&!state.done.includes(lab.id)){state.done.push(lab.id);persist()}
   return send(200,{result,checks,done:state.done})
  }
  if(['/drill-new','/drill-clean'].includes(r.url)&&data.previous===state.active){
   void change(r.url==='/drill-new'?lab:null)
   return send(202,{status})
  }
  send(404,{})
 }catch{send(500,{error:'Không thể kiểm tra node. Hãy thử lại hoặc reset bài.'})}
})
server.on('upgrade',async(r,s,h)=>{
 if(r.headers.host!==host||r.headers.origin!==origin||!auth(r)||!state.active||r.url!=='/shell/'+name+'/'+state.node||!await valid().catch(()=>false)||!state.active||r.url!=='/shell/'+name+'/'+state.node)return s.destroy()
 ws.handleUpgrade(r,s,h,client=>attachTerminal(name,client,(_,cmd)=>sh(cmd)))
})
server.listen(8873,'127.0.0.1',()=>fs.writeFileSync('.state/rescue-key',key))
