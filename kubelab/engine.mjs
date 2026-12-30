import {spawn} from 'node:child_process'
import {setTimeout as sleep} from 'node:timers/promises'
import {seeds} from './tasks.mjs'
const base=['--context','desktop-linux']
const name='cka-control', net='cka-practice-net', label='cka.lab=local',shellNet='cka-console-internal'
export function docker(args,input='',timeout=60000){
 return new Promise((resolve,reject)=>{
  const p=spawn('docker',[...base,...args],{windowsHide:true,stdio:'pipe'});let out='',err=''
  const t=setTimeout(()=>p.kill(),timeout)
  p.stdout.setEncoding('utf8').on('data',x=>out+=x)
  p.stderr.setEncoding('utf8').on('data',x=>err+=x)
  p.on('error',reject)
  p.stdin.on('error',()=>{})
  p.on('close',code=>{clearTimeout(t);if(code===0)resolve(out.trim());else reject(Error((err||'Docker chưa sẵn sàng').slice(-420)))})
  p.stdin.end(input)
 })
}
const kube=(args,input)=>docker(['exec','-i',name,'kubectl','--request-timeout=25s',...args],input)
export const terminal=ns=>spawn('docker',[...base,'exec','-i',ns,'python','/opt/bridge.py'],{windowsHide:true,stdio:'pipe'})
export const run=(ns,script)=>docker(['exec','-i',ns,'bash','-s'],script+'\n',120000)
const apply=items=>kube(['apply','-f','-'],JSON.stringify({apiVersion:'v1',kind:'List',items}))
async function owned(type,id){
 const raw=await docker([type,'inspect',id]).catch(()=>'')
 if(!raw)return null
 const x=JSON.parse(raw)[0]
 if((x.Config?.Labels||x.Labels)?.['cka.lab']!=='local')throw Error('Tên đã dùng ngoài lab: '+id)
 return x
}
export async function cluster(){
 await docker(['info','--format','{{.ServerVersion}}'])
 if(!await owned('network',net))await docker(['network','create','--label',label,net])
 if(!await owned('network',shellNet))await docker(['network','create','--internal','--label',label,shellNet])
 const c=await owned('container',name)
 if(!c)await docker(['run','-d','--privileged','--name',name,'--hostname',name,'--label',label,'--network',net,'--tmpfs','/run','--tmpfs','/var/run','--memory','3g','--cpus','3','rancher/k3s:v1.37.0-k3s1','server','--disable','traefik,servicelb,metrics-server','--disable-cloud-controller','--node-name',name,'--tls-san',name],null,420000)
 else if(!c.State.Running)await docker(['start',name])
 if(!c?.NetworkSettings?.Networks?.[shellNet])await docker(['network','connect',shellNet,name])
 for(let i=0;i<50;i++){
  if(await kube(['get','node',name,'-o','name']).catch(()=>''))break
  await sleep(1400)
 }
 await kube(['wait','node/'+name,'--for=condition=Ready','--timeout=20s'])
 if(!await docker(['image','ls','-q','cka-terminal:local']))await docker(['build','-t','cka-terminal:local','terminal'],'',420000)
 const images=await docker(['exec',name,'crictl','images'])
 for(const tag of ['nginx:alpine','busybox:1.37'])if(!images.includes('/'+tag.split(':')[0]+' '))await docker(['exec',name,'crictl','pull','docker.io/library/'+tag],'',180000)
}
const rbac='rbac.authorization.k8s.io'
const role=(kind,title,fields)=>({apiVersion:rbac+'/v1',kind,metadata:{name:title},...fields})
export async function prepare(ns,reset=false,seed=ns!=='cka-study'){
 if(!['cka-study','cka-mock','cka-verify','cka-drills'].includes(ns))throw Error('Namespace không hợp lệ')
 const old=await kube(['get','ns',ns,'--ignore-not-found','-o','json'])
 if(old&&JSON.parse(old).metadata.labels['cka.lab']!=='local')throw Error('Namespace không thuộc bài thực hành')
 const client=await owned('container',ns)
 if(reset&&old){
  await kube(['delete','namespace',ns,'--wait=false'])
  for(let i=0;i<65;i++){
   if(!await kube(['get','namespace',ns,'-o','name','--ignore-not-found']))break
   if(i===64)throw Error('Namespace cũ đang dọn dẹp. Hãy thử lại sau.')
   await sleep(1500)
  }
 }
 if(reset&&client)await docker(['rm','-f',ns])
 await apply([{apiVersion:'v1',kind:'Namespace',metadata:{name:ns,labels:{'cka.lab':'local','pod-security.kubernetes.io/enforce':'baseline'}}}])
 const subject={kind:'ServiceAccount',name:'candidate',namespace:ns}
 const ref=name=>({apiGroup:rbac,kind:'ClusterRole',name})
 const quotas=role('Role','cka-budget',{rules:[{apiGroups:[''],resources:['resourcequotas'],verbs:['create','update','patch','delete']}]})
 const quotaBinding=role('RoleBinding','cka-budget',{roleRef:{apiGroup:rbac,kind:'Role',name:'cka-budget'},subjects:[subject]})
 quotas.metadata.namespace=quotaBinding.metadata.namespace=ns
 const binding=role('RoleBinding','candidate',{roleRef:ref('admin'),subjects:[subject]})
 binding.metadata.namespace=ns
 const extraStudy=ns==='cka-study'?[
  role('ClusterRole','cka-study-extra',{rules:[
   {apiGroups:['scheduling.k8s.io'],resources:['priorityclasses'],verbs:['get','list','create','update','patch','delete']},
   {apiGroups:['rbac.authorization.k8s.io'],resources:['clusterroles','clusterrolebindings'],verbs:['get','list','create','update','patch','delete','bind','escalate']},
   {apiGroups:['apiextensions.k8s.io'],resources:['customresourcedefinitions'],verbs:['get','list','create','update','patch','delete']},
   {apiGroups:['cka.lab'],resources:['widgets'],verbs:['*']}
  ]}),
  role('ClusterRoleBinding','cka-study-extra',{roleRef:ref('cka-study-extra'),subjects:[subject]})
 ]:[]
 await apply([{apiVersion:'v1',kind:'ServiceAccount',metadata:{name:'candidate',namespace:ns}},binding,quotas,quotaBinding,
 role('ClusterRole','cka-inspect',{rules:[{apiGroups:[''],resources:['nodes','namespaces','persistentvolumes'],verbs:['get','list']},{apiGroups:['storage.k8s.io'],resources:['storageclasses'],verbs:['get','list']}]}),
 role('ClusterRoleBinding',ns+'-inspect',{roleRef:ref('cka-inspect'),subjects:[subject]}),...extraStudy])
 if(!client||reset)await docker(['run','-d','--name',ns,'--hostname',ns,'--network',shellNet,'--label',label,'--memory','480m','--cpus','1.5','--pids-limit','128','--cap-drop=ALL','--security-opt=no-new-privileges','--init','cka-terminal:local'])
 else if(!client.State.Running)await docker(['start',ns])
 const ca=await kube(['config','view','--raw','-o','jsonpath={.clusters[0].cluster.certificate-authority-data}'])
 const token=await kube(['create','token','candidate','-n',ns,'--duration=24h'])
 const cfg={apiVersion:'v1',kind:'Config',clusters:[{name,cluster:{server:'https://cka-control:6443','certificate-authority-data':ca}}],users:[{name:'candidate',user:{token}}],contexts:[{name:ns,context:{cluster:name,user:'candidate',namespace:ns}}],'current-context':ns}
 await docker(['exec','-i',ns,'sh','-c','umask 077; mkdir -p .kube && cat > .kube/config'],JSON.stringify(cfg))
 if(seed&&(!old||reset))await apply(seeds.map(x=>({...x,metadata:{...x.metadata,namespace:ns}})))
 await run(ns,"kubectl get pods --request-timeout=10s")
}
export async function snapshot(ns){
 const list='pods,deployments,services,configmaps,secrets,roles,rolebindings,serviceaccounts,networkpolicies,ingresses,pvc,resourcequotas,limitranges,horizontalpodautoscalers,endpointslices,jobs,cronjobs,daemonsets,statefulsets,poddisruptionbudgets'
 const items=JSON.parse(await kube(['get',list,'-n',ns,'-o','json'])).items
 if(ns==='cka-study'){
  try{
   const cl=JSON.parse(await kube(['get','priorityclasses,clusterroles,clusterrolebindings,customresourcedefinitions','-o','json'])).items
   items.push(...cl)
  }catch{}
  try{
   const wd=JSON.parse(await kube(['get','widgets.cka.lab','-n',ns,'-o','json'])).items
   items.push(...wd)
  }catch{}
 }
 return items
}
export async function readFile(ns,path){
 if(!/^[a-z0-9.-]+$/.test(path))throw Error('Invalid file')
 return docker(['exec',ns,'sh','-c','test -f "$1" && head -c 4096 "$1" || true','read',path])
}
if(process.argv[1]?.replaceAll('\\','/').split('/').pop()==='engine.mjs'){await cluster();await prepare('cka-study');console.log(await run('cka-study','kubectl get nodes; kubectl auth can-i create deployments; kubectl auth can-i delete nodes; helm version --short; pwd'));console.log('Resources', (await snapshot('cka-study')).length)}
