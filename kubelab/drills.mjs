import fs from 'node:fs'
import {prepare,run} from './engine.mjs'
const ns='cka-drills',path='.state/drills.json'
const bank=JSON.parse(fs.readFileSync('drills/bank.json'))
const list=bank.map(({id,title,topic,q,fix,hint,solution,cli,seed,guide})=>({id,title,topic,q,fix,hint,solution,cli,seed:!!seed,guide}))
const state=fs.existsSync(path)?JSON.parse(fs.readFileSync(path)):{active:0,done:[]}
function save(){fs.writeFileSync(path+'.tmp',JSON.stringify(state));fs.renameSync(path+'.tmp',path)}
let ready=false
export const drillReady=()=>ready&&state.active
export async function drills(action,d,close){
 const b=bank[d?.id-1]
 if(action==='bank'){
  if(state.active&&!ready){await prepare(ns,false,false);ready=true}
  return {...state,list}
 }
 if(!b||b.id!==d.id)throw Error('Bài không hợp lệ')
 if(action==='verify'){
  if(!ready||state.active!==b.id)throw Error('Cần mở lại bài đang làm.')
  const result=await run(ns,b.verify).then(x=>x==='PASS').catch(()=>false)
  if(result&&!state.done.includes(b.id)){state.done.push(b.id);save()}
  return {...state,result}
 }
 if(!['new','clean'].includes(action)||d.previous!==state.active)throw Error('Bài đã đổi. Tải lại trang.')
 close();ready=false
 const reset=!!state.active
 state.active=0;save()
 try{
  await prepare(ns,reset,false)
  if(action==='new'){await run(ns,b.prep);state.active=b.id;ready=true}
  save()
 }catch(err){state.active=b.id;save();throw err}
 return state
}
