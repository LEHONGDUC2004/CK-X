import {docker} from './engine.mjs'
import {install,cfg,init,kube,cni} from './multi-labs.mjs'
import {preload} from './images.mjs'
import {setTimeout as sleep} from 'node:timers/promises'
export const name='cka-rescue'
const network='cka-rescue-net',label='cka.rescue=1',image='cka-rescue:1'
export async function inspect(type='container'){
 const id=type==='network'?network:name
 let raw
 try{raw=await docker([type,'inspect',id])}catch(e){if(/no such|not found/i.test(e.message))return null;throw e}
 const x=JSON.parse(raw)[0]
 if((x.Config?.Labels||x.Labels)?.['cka.rescue']!=='1'||(type==='container'&&(x.Config.Image!==image||x.Mounts.some(m=>m.Type==='bind'))))throw Error('Tên tài nguyên bị trùng, dừng để bảo vệ dữ liệu.')
 if(type==='network'&&(!x.Internal||x.IPAM.Config[0].Subnet!=='172.30.248.0/24'))throw Error('Mạng lab không đúng cấu hình.')
 return x
}
export const sh=(s,t=30000)=>docker(['exec','-i','-w','/root',name,'bash','-es'],s+'\n',t)
export async function remove(){
 const c=await inspect()
 if(c)await docker(['rm','-f','-v',c.Id])
}
export async function build(report=console.log){
 report('Kiểm tra Docker và mạng riêng')
 if(!await inspect('network'))await docker(['network','create','--internal','--subnet','172.30.248.0/24','--label',label,network])
 if(!await docker(['image','ls','-q',image])){
  report('Dựng image riêng cho lab')
  if(!await docker(['image','ls','-q','cka-kadm:1.37']))await docker(['build','-t','cka-kadm:1.37','multi'],'',600000)
  await docker(['build','-t',image,'rescue'],'',600000)
 }
 await remove()
 await docker(['run','-d','--name',name,'--hostname',name,'--label',label,'--network',network,'--ip','172.30.248.10','--privileged','--cgroupns=private','--memory','2700m','--cpus','2','--tmpfs','/run','--tmpfs','/tmp','--volume','/var','--sysctl','net.ipv4.ip_forward=1',image])
 report('Nạp image cho containerd trong node')
 for(let n=0;n<55;n++){
  if(await sh('systemctl is-active containerd && crictl images -q | head -1',6000).catch(()=>''))break
  if(n===54)throw Error('containerd chưa sẵn sàng')
  await sleep(1200)
 }
 await preload(name)
 report('Khởi tạo API server, etcd và các static Pod')
 await sh([install,cfg.replaceAll('172.29.244.10','172.30.248.10').replaceAll('kadm-cp',name),init,kube].join('\n'),260000)
 report('Kiểm tra CNI và sức khỏe node')
 await sh(cni.replace('kadm-cp',name)+'\nkubectl taint node cka-rescue node-role.kubernetes.io/control-plane:NoSchedule-\nmkdir -p /backup /root/hold\ncrictl ps',155000)
}
if(process.argv[1]?.endsWith('rescue-engine.mjs')&&process.argv[2]==='--new')await build()
