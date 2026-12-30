import fs from 'node:fs'
import {course,gradeMulti} from './multi-labs.mjs'
import {names,prepareFleet,stopFleet,connectNode} from './nodes.mjs'
const file='.state/multi.json'
const record=fs.existsSync(file)?JSON.parse(fs.readFileSync(file)):{index:0,passed:{},done:[]}
function save(){fs.writeFileSync(file+'.tmp',JSON.stringify(record));fs.renameSync(file+'.tmp',file)}
const clients=new Set()
let phase='idle',status='',checking=false
function info(){return {phase,status,course,index:record.index,done:record.done,passed:record.passed,names}}
const closeAll=()=>clients.forEach(ws=>ws.close())
async function change(action){
 phase='waiting'
 closeAll()
 status=action==='pause'?'Đang tạm dừng ba node':'Đang kiểm tra môi trường'
 try{
  if(action==='pause'){await stopFleet();phase='idle';status='Ba node đã tạm dừng. Tiến độ và dữ liệu được giữ nguyên.'}
  else{
   if(action==='rebuild'){record.index=0;record.passed={};record.done=[];delete record.invocation;save()}
   await prepareFleet(action==='rebuild',msg=>status=msg)
   phase='ready';status=''
  }
 }catch(e){
  console.error('Kubeadm',e.message)
  phase='idle';status='Không chuẩn bị được node. Kiểm tra Docker Desktop, dung lượng máy và .state/errors.log. Bạn có thể thử lại.'
 }
}
export async function multiAction(action,data){
 if(action==='nodes-info')return info()
 if(phase==='waiting'||checking)throw Error('Cụm đang xử lý. Hãy đợi một chút.')
 if(['resume','pause','rebuild'].includes(action)){
  if(action==='rebuild'&&data.confirm!=='REBUILD')throw Error('Chưa xác nhận làm lại cụm')
  void change(action)
  return info()
 }
 if(phase!=='ready')throw Error('Hãy mở cụm trước khi thực hành.')
 const i=data.i
 if(!Number.isInteger(i)||!course[i])throw Error('Bài không hợp lệ')
 if(action==='nodes-check'){
  checking=true
  try{
   const results=await gradeMulti(i,record)
   record.passed[i]=results
   if(results.length===course[i].criteria.length&&results.every(Boolean)&&!record.done.includes(i))record.done.push(i)
  }finally{checking=false}
 }else if(action!=='nodes-go')throw Error('Yêu cầu không hợp lệ')
 record.index=i;save()
 return info()
}
export function multiSocket(id,ws){
 if(!names.includes(id)||phase!=='ready'||clients.size>=9)return ws.close()
 clients.add(ws)
 ws.on('close',()=>clients.delete(ws))
 connectNode(id,ws)
}
