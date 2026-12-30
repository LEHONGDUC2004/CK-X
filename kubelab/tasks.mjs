const arch='Cluster Architecture, Installation & Configuration', work='Workloads & Scheduling', net='Services & Networking', storage='Storage', debug='Troubleshooting'
const obj=(kind,name,spec={},apiVersion='v1')=>({apiVersion,kind,metadata:{name},spec})
function deploy(name,extra={},container={}) {
  const labels={app:name}
  return obj('Deployment',name,{replicas:1,selector:{matchLabels:labels},template:{metadata:{labels},spec:{containers:[{name,image:'nginx:alpine',...container}],...extra}}},'apps/v1')
}
export const seeds=[
 deploy('checkout',{nodeSelector:{rack:'retired'}}),
 deploy('ledger',{}, {envFrom:[{configMapRef:{name:'ledger-settings'}}]}),
 deploy('gateway'),obj('Service','gateway',{selector:{app:'legacy'},ports:[{port:80,targetPort:80}]}),
 deploy('monitor',{}, {readinessProbe:{httpGet:{path:'/',port:9090},periodSeconds:3}}),
 deploy('worker',{}, {image:'busybox:1.37',command:['sh','-c','exit 2']})
]
const exists=(item)=>!!item
const same=(a,b)=>JSON.stringify(Object.keys(a||{}).sort())===JSON.stringify(Object.keys(b).sort())&&Object.entries(b).every(([k,v])=>a[k]===v)
const exact=(a,b)=>Array.isArray(a)&&a.length===b.length&&b.every(v=>a.includes(v))
const image=(c,n='nginx:alpine')=>c?.image?.replace(/^(docker.io\/)?(library\/)?/,'')===n
const ready=d=>d?.status?.observedGeneration>=d?.metadata?.generation&&d.status.updatedReplicas===d.spec.replicas&&d.status.readyReplicas===d.spec.replicas&&d.status.replicas===d.spec.replicas&&d.spec.replicas>0
const running=p=>p?.status?.phase==='Running'&&p.status.conditions?.some(c=>c.type==='Ready'&&c.status==='True')
const q=(domain,points,title,body,solution,check)=>({domain,points,title,body,solution,check})
const yaml=(s)=>"kubectl apply -f - <<'EOF'\n"+s+"\nEOF"
const patch=(name,changes)=>"kubectl patch deployment "+name+" -p '"+JSON.stringify({spec:{template:{spec:changes}}})+"'"
const fix=(n,title,body,cmd,verify)=>q(debug,6,title,body+' Keep the Deployment name, original image and one replica. The updated replica must be Ready.',cmd,g=>{
 const d=g('Deployment',n),t=d?.spec.template.spec,c=t?.containers[0]
 const ok=d?.spec.replicas===1&&image(c,n==='worker'?'busybox:1.37':'nginx:alpine')&&verify(t,c,g)
 return [[4,'Sửa đúng nguyên nhân và giữ cấu hình yêu cầu',ok],[2,'Replica mới đã Ready',ok&&ready(d)]]
})
export const tasks=[
q(arch,6,'Service account','Create a ServiceAccount named auditor. Prevent automatic mounting of its API token by setting automountServiceAccountToken to false on the ServiceAccount.',yaml('apiVersion: v1\nkind: ServiceAccount\nmetadata:\n  name: auditor\nautomountServiceAccountToken: false'),g=>{
 const a=g('ServiceAccount','auditor')
 return [[3,'Tạo ServiceAccount auditor',exists(a)],[3,'Tắt tự động gắn token',a?.automountServiceAccountToken===false]]
}),
q(arch,7,'Read-only access','Create a Role named pod-reader. Grant only get, list and watch on all pods in the current namespace. Do not grant access to subresources.','kubectl create role pod-reader --verb=get,list,watch --resource=pods',g=>{
 const r=g('Role','pod-reader')?.rules
 const safe=r?.length>0&&r.every(x=>exact(x.apiGroups,[''])&&exact(x.resources,['pods'])&&!x.resourceNames?.length&&x.verbs.every(v=>['get','list','watch'].includes(v)))
 return [[3,'Chỉ cấp quyền đọc trên pods',safe],[4,'Đủ get, list, watch',safe&&exact([...new Set(r.flatMap(x=>x.verbs))],['get','list','watch'])]]
}),
q(arch,6,'Bind a role','Create a RoleBinding named audit-access that binds Role pod-reader to only the auditor ServiceAccount in the current namespace.',"kubectl create rolebinding audit-access --role=pod-reader --serviceaccount=$(kubectl config view --minify -o jsonpath='{..namespace}'):auditor",(g,ns)=>{
 const r=g('RoleBinding','audit-access'),s=r?.subjects?.[0]
 return [[3,'Tham chiếu đúng Role',r?.roleRef.kind==='Role'&&r.roleRef.name==='pod-reader'],[3,'Đúng ServiceAccount và namespace',r?.subjects?.length===1&&s?.kind==='ServiceAccount'&&s.name==='auditor'&&(!s.namespace||s.namespace===ns)]]
}),
q(arch,6,'Resource quota','Create a ResourceQuota named team-budget. Limit the namespace to 30 pods and 8 Services. Configure only these two limits.','kubectl create quota team-budget --hard=pods=30,services=8',g=>{
 const h=g('ResourceQuota','team-budget')?.spec
 return [[3,'Giới hạn 30 pods',h?.hard.pods==='30'&&!h.scopes?.length&&!h.scopeSelector],[3,'Giới hạn 8 services, không có hạn mức khác',h?.hard.services==='8'&&Object.keys(h.hard).length===2&&!h.scopes?.length&&!h.scopeSelector]]
}),
q(work,5,'Replicated workload','Create a Deployment named web with two Ready replicas of nginx:alpine. The Pod template must have the label app=web.','kubectl create deployment web --image=nginx:alpine --replicas=2',g=>{
 const d=g('Deployment','web'),ok=image(d?.spec.template.spec.containers[0])&&d.spec.template.metadata.labels?.app==='web'
 return [[3,'Đúng image và nhãn Pod',ok],[2,'Có 2 replica Ready',ok&&d.spec.replicas===2&&ready(d)]]
}),
q(work,5,'Rollout strategy','Configure the web Deployment for a RollingUpdate with maxUnavailable set to 0 and maxSurge set to 1. Use absolute numbers.',"kubectl patch deployment web -p '{\"spec\":{\"strategy\":{\"type\":\"RollingUpdate\",\"rollingUpdate\":{\"maxUnavailable\":0,\"maxSurge\":1}}}}'",g=>{
 const s=g('Deployment','web')?.spec.strategy,r=s?.rollingUpdate
 return [[3,'RollingUpdate, không giảm số pod',s?.type==='RollingUpdate'&&r?.maxUnavailable===0],[2,'Tăng tối đa 1 pod',r?.maxSurge===1]]
}),
q(work,5,'Schedule a pod','Create a running Pod named probe with image busybox:1.37. Use a nodeSelector for kubernetes.io/os=linux. Keep it running with sleep 14400.',"kubectl run probe --image=busybox:1.37 --overrides='{\"spec\":{\"nodeSelector\":{\"kubernetes.io/os\":\"linux\"}}}' --command -- sleep 14400",g=>{
 const p=g('Pod','probe'),c=p?.spec.containers[0]
 return [[2,'nodeSelector chọn Linux',p?.spec.nodeSelector?.['kubernetes.io/os']==='linux'],[3,'BusyBox chạy sleep 14400',image(c,'busybox:1.37')&&[...c.command||[],...c.args||[]].join(' ').includes('sleep 14400')&&running(p)]]
}),
q(net,6,'Expose web','Create a ClusterIP Service named web-svc that selects app=web. Forward TCP port 8080 to target port 80.','kubectl create service clusterip web-svc --tcp=8080:80\nkubectl patch service web-svc -p \'{"spec":{"selector":{"app":"web"}}}\'',g=>{
 const s=g('Service','web-svc')?.spec
 return [[3,'ClusterIP chọn app=web',s?.type==='ClusterIP'&&s.clusterIP!=='None'&&same(s.selector,{app:'web'})],[3,'TCP 8080 đến 80',s?.ports?.some(p=>p.port===8080&&p.targetPort===80&&p.protocol==='TCP')]]
}),
q(net,7,'Network isolation','Create a NetworkPolicy named isolate-vault. Select exactly app=vault. Deny all incoming connections while leaving egress unaffected.',yaml('apiVersion: networking.k8s.io/v1\nkind: NetworkPolicy\nmetadata:\n  name: isolate-vault\nspec:\n  podSelector:\n    matchLabels:\n      app: vault\n  policyTypes: [Ingress]\n  ingress: []'),g=>{
 const s=g('NetworkPolicy','isolate-vault')?.spec
 return [[3,'Chọn đúng app=vault',same(s?.podSelector?.matchLabels,{app:'vault'})&&!s.podSelector.matchExpressions?.length],[4,'Chỉ chặn toàn bộ ingress',exact(s?.policyTypes,['Ingress'])&&!s.ingress?.length]]
}),
q(net,7,'Ingress routing','Create an Ingress resource named web-route for host lab.example.test. Use Prefix path /shop and route to web-svc on port 8080. Only the manifest is assessed. No Ingress controller is installed.','kubectl create ingress web-route --rule="lab.example.test/shop*=web-svc:8080"',g=>{
 const r=g('Ingress','web-route')?.spec.rules?.find(r=>r.host==='lab.example.test'),p=r?.http?.paths?.find(p=>p.path==='/shop'&&p.pathType==='Prefix')
 return [[3,'Host và Prefix đúng',!!p],[4,'Chuyển tiếp tới web-svc:8080',p?.backend.service?.name==='web-svc'&&p?.backend.service?.port.number===8080]]
}),
q(storage,5,'Dynamic volume','Create a PersistentVolumeClaim named cache-data using StorageClass local-path. Request 128Mi with access mode ReadWriteOnce. Pending is acceptable until a consumer is scheduled.',yaml('apiVersion: v1\nkind: PersistentVolumeClaim\nmetadata:\n  name: cache-data\nspec:\n  storageClassName: local-path\n  accessModes: [ReadWriteOnce]\n  resources:\n    requests:\n      storage: 128Mi'),g=>{
 const s=g('PersistentVolumeClaim','cache-data')?.spec
 return [[2,'local-path và ReadWriteOnce',s?.storageClassName==='local-path'&&exact(s.accessModes,['ReadWriteOnce'])],[3,'Dung lượng 128Mi',['128Mi','134217728','131072Ki'].includes(s?.resources?.requests?.storage)]]
}),
q(storage,5,'Mount a claim','Create a running Pod named cache using nginx:alpine. Mount cache-data read-write at /cache in the nginx container. The claim must become Bound.',yaml('apiVersion: v1\nkind: Pod\nmetadata:\n  name: cache\nspec:\n  containers:\n  - name: cache\n    image: nginx:alpine\n    volumeMounts:\n    - name: data\n      mountPath: /cache\n  volumes:\n  - name: data\n    persistentVolumeClaim:\n      claimName: cache-data'),g=>{
 const p=g('Pod','cache'),v=p?.spec.volumes?.find(v=>v.persistentVolumeClaim?.claimName==='cache-data'&&!v.persistentVolumeClaim.readOnly),ok=v&&p.spec.containers.some(c=>image(c)&&c.volumeMounts?.some(m=>m.name===v.name&&m.mountPath==='/cache'&&!m.readOnly))
 return [[3,'Gắn PVC đọc ghi vào /cache',ok],[2,'Pod Ready và PVC Bound',ok&&running(p)&&g('PersistentVolumeClaim','cache-data')?.status.phase==='Bound']]
}),
fix('checkout','Pending workload','Investigate why checkout cannot be scheduled. Remove the obsolete rack selector from its Pod template.',patch('checkout',{nodeSelector:{rack:null}}),t=>!('rack' in (t.nodeSelector||{}))),
fix('ledger','Missing configuration','Diagnose the ledger Deployment. Create the missing ConfigMap with MODE=live and keep the original envFrom reference.','kubectl create configmap ledger-settings --from-literal=MODE=live',(_,c,g)=>c.envFrom?.some(e=>e.configMapRef?.name==='ledger-settings'&&!e.configMapRef.optional)&&g('ConfigMap','ledger-settings')?.data?.MODE==='live'),
q(debug,6,'Empty endpoints','Service gateway has no backends. Fix only its selector so it targets the gateway Deployment using app=gateway. Keep port 80 and wait for a Ready endpoint.',"kubectl patch service gateway -p '{\"spec\":{\"selector\":{\"app\":\"gateway\"}}}'",g=>{
 const s=g('Service','gateway')?.spec,ok=same(s?.selector,{app:'gateway'})&&s.ports?.some(p=>p.port===80&&p.targetPort===80)
 return [[3,'Selector và port đúng',ok],[3,'EndpointSlice có backend Ready',ok&&g.all.some(x=>x.kind==='EndpointSlice'&&x.metadata.labels?.['kubernetes.io/service-name']==='gateway'&&x.endpoints?.some(e=>e.conditions?.ready&&e.targetRef?.kind==='Pod'&&g('Pod',e.targetRef.name)?.metadata.labels?.app==='gateway'))]]
}),
fix('monitor','Readiness failure','Investigate monitor. Fix the existing readiness probe to use HTTP GET / on port 80. Do not remove the probe.',patch('monitor',{containers:[{name:'monitor',readinessProbe:{httpGet:{path:'/',port:80}}}]}),(_,c)=>{const p=c.readinessProbe?.httpGet;return p?.port===80&&p.path==='/'&&p.scheme==='HTTP'}),
fix('worker','Restart loop','The worker container exits immediately. Configure it to run sleep 14400 instead of its failing command.',patch('worker',{containers:[{name:'worker',command:['sleep','14400'],args:null}]}),(_,c)=>[...c.command||[],...c.args||[]].join(' ').includes('sleep 14400'))
]
export function grade(all,ns){
 const get=(k,n)=>all.find(x=>x.kind===k&&x.metadata.name===n&&!x.metadata.deletionTimestamp)
 get.all=all.filter(x=>!x.metadata.deletionTimestamp)
 return tasks.map(t=>{
  const checks=t.check(get,ns).map(([points,text,pass])=>({points,text,pass:!!pass}))
  if(checks.reduce((s,c)=>s+c.points,0)!==t.points)throw Error('Rubric error')
  return {checks,score:checks.reduce((s,c)=>s+(c.pass?c.points:0),0)}
 })
}
