import {spawn} from 'node:child_process'
import {randomBytes} from 'node:crypto'
import {setTimeout as wait} from 'node:timers/promises'
import {docker} from './engine.mjs'
import {preload} from './images.mjs'
export const names=['kadm-cp','kadm-w1','kadm-w2']
const network='cka-kadm',image='cka-kadm:1.37'
async function inspect(id,kind='container'){
 if(![network,...names].includes(id))throw Error('Node không hợp lệ')
 const raw=await docker([kind,'inspect',id]).catch(()=>'')
 if(!raw)return null
 const c=JSON.parse(raw)[0]
 if((c.Config?.Labels||c.Labels)?.['cka.kadm']!=='local'||(kind==='container'&&c.Config.Image!==image))throw Error('Tên bị trùng với tài nguyên ngoài lab.')
 return c
}
export async function shell(id,script,timeout=45000){
 if(!names.includes(id))throw Error('Node không hợp lệ')
 return docker(['exec','-i','-w','/root',id,'bash','-es'],script+'\n',timeout)
}
export async function prepareFleet(reset=false,report=()=>{}){
 report('Kiểm tra Docker Desktop')
 await docker(['info','--format','{{.ServerVersion}}'])
 const net=await inspect(network,'network')
 if(!net)await docker(['network','create','--label','cka.kadm=local','--opt','com.docker.network.bridge.enable_ip_masquerade=false','--subnet','172.29.244.0/24',network])
 else if(net.Internal||net.Options?.['com.docker.network.bridge.enable_ip_masquerade']!=='false'||net.IPAM.Config[0].Subnet!=='172.29.244.0/24')throw Error('Kiểm tra lại mạng cka-kadm')
 if(!await docker(['image','ls','-q',image])){
  report('Đang tải bộ cài Kubernetes v1.37')
  await docker(['build','-t',image,'multi'],'',600000)
 }
 for(const [i,id] of names.entries()){
  report('Đang chuẩn bị '+id+' · '+(i+1)+'/3')
  let c=await inspect(id)
  if(c&&reset){await docker(['rm','-f','-v',c.Id]);c=null}
  if(!c){
   await docker(['run','-d','--name',id,'--hostname',id,'--network',network,'--ip','172.29.244.'+(10+i),'--label','cka.kadm=local','--privileged','--cgroupns=private','--memory',i?'1100m':'2g','--cpus','2','--tmpfs','/run','--tmpfs','/tmp','--volume','/var','--sysctl','net.ipv4.ip_forward=1',image])
  }else if(!c.State.Running)await docker(['start',id])
  for(let n=0;n<50;n++){
   if(await shell(id,'systemctl is-active containerd && crictl images -q | head -1',7000).catch(()=>false))break
   if(n===49)throw Error('Không khởi động được containerd trên '+id)
   await wait(1200)
  }
  if(!await shell(id,'test -f /var/cka-loaded && echo ok').catch(()=>'')){
   await preload(id)
   await shell(id,'crictl inspecti registry.k8s.io/pause:3.10.2 >/dev/null && touch /var/cka-loaded')
  }
 }
}
export async function stopFleet(){
 for(const id of [...names].reverse()){
  const c=await inspect(id)
  if(c?.State.Running)await docker(['stop','-t','10',c.Id])
 }
}
export async function fleetStatus(){
 return Promise.all(names.map(async id=>{
  const c=await inspect(id)
  return !!c?.State.Running
 }))
}
export function connectNode(id,ws){
 if(!names.includes(id))return ws.close()
 attachTerminal(id,ws,shell)
}
export function attachTerminal(id,ws,shell){
 if(!names.includes(id)&&id!=='cka-rescue')return ws.close()
 const path='/run/cka-'+randomBytes(12).toString('hex')
 const p=spawn('docker',['--context','desktop-linux','exec','-i','-e','TERM=xterm-256color','-w','/root',id,'script','-qefc','tty > '+path+'; exec bash --rcfile /opt/cka/bashrc -i','/dev/null'],{windowsHide:true,stdio:'pipe'})
 let timer
 const send=buf=>{if(ws.readyState===1)ws.send(buf)}
 p.stdout.on('data',send);p.stderr.on('data',send)
 p.stdin.on('error',()=>ws.close())
 ws.on('message',buf=>{
  try{
   const {cols,rows,data}=JSON.parse(buf.toString())
   if(typeof data==='string')p.stdin.write(data)
   else if(Number.isInteger(cols)&&Number.isInteger(rows)&&cols>0&&cols<=600&&rows>0&&rows<=300){
    clearTimeout(timer)
    timer=setTimeout(()=>shell(id,'for n in 1 2 3 4 5; do test -s '+path+' && break; sleep 0.3; done; dev=$(cat '+path+'); [[ $dev =~ ^/dev/pts/[0-9]+$ ]] && stty -F "$dev" rows '+rows+' cols '+cols).catch(()=>{}),300)
   }
  }catch{ws.close()}
 })
 ws.on('close',()=>{clearTimeout(timer);p.stdin.end();setTimeout(()=>{if(p.exitCode===null)p.kill()},2400).unref()})
 p.on('error',()=>ws.close());p.on('close',()=>ws.close());ws.on('error',()=>ws.close())
}
