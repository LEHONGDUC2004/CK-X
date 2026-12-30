import {names,shell} from './nodes.mjs'
const [cp,w1,w2]=names
export const install="cd /opt/cka && sha256sum -c SHA256SUMS && install -m 0755 kubeadm kubelet kubectl /usr/bin/\ncd /root\nsystemctl enable kubelet\nkubeadm version -o short"
export const cfg="cat > /root/init.yaml <<'EOF'\napiVersion: kubeadm.k8s.io/v1beta4\nkind: InitConfiguration\nlocalAPIEndpoint:\n  advertiseAddress: 172.29.244.10\nnodeRegistration:\n  name: kadm-cp\n  criSocket: unix:///run/containerd/containerd.sock\n---\napiVersion: kubeadm.k8s.io/v1beta4\nkind: ClusterConfiguration\nkubernetesVersion: v1.37.0\nnetworking:\n  serviceSubnet: 10.108.0.0/16\n  podSubnet: 10.244.0.0/16\n---\napiVersion: kubelet.config.k8s.io/v1beta1\nkind: KubeletConfiguration\ncgroupDriver: systemd\ncgroupRoot: /kubelet\nfailSwapOn: false\n---\napiVersion: kubeproxy.config.k8s.io/v1alpha1\nkind: KubeProxyConfiguration\nconntrack:\n  maxPerCore: 0\n  min: 0\nEOF"
export const init="kubeadm init --config /root/init.yaml --skip-token-print --skip-certificate-key-print"
export const kube="mkdir -p /root/.kube\ninstall -m 0600 /etc/kubernetes/admin.conf /root/.kube/config\nkubectl get nodes"
export const cni="kubectl apply -f /opt/cka/kindnet.yaml\nkubectl wait --for=condition=Ready node/kadm-cp --timeout=120s"
const yaml=s=>"kubectl apply -f - <<'EOF'\n"+s+"\nEOF"
export const shop=yaml(`apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 4
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      topologySpreadConstraints:
      - maxSkew: 1
        topologyKey: kubernetes.io/hostname
        whenUnsatisfiable: ScheduleAnyway
        labelSelector:
          matchLabels:
            app: web
      containers:
      - name: web
        image: nginx:alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 80`)
export const reserved=yaml(`apiVersion: v1
kind: Pod
metadata:
  name: reserved
spec:
  nodeSelector:
    pool: green
  tolerations:
  - key: dedicated
    operator: Equal
    value: labs
    effect: NoSchedule
  containers:
  - name: app
    image: busybox:1.37
    command: ["sleep", "86400"]`)
const S=(node,title,code,tip)=>({node,title,code,tip})
const C=(t,c,h)=>S(cp,t,c,h)
const W=(t,c,h)=>names.map(n=>S(n,t+' · '+n,c,h))
const lesson=(title,group,goal,steps,criteria)=>({title,group,goal,steps,criteria})
const a='01 · Dựng cụm', b='02 · Phân phối ứng dụng', c='03 · Bảo trì và phục hồi'
export const course=[
lesson('Cài bộ công cụ',a,'Ba node Linux độc lập đã có systemd và containerd. Bạn sẽ tự cài kubeadm để dựng cụm, kubelet để quản lý Pod trên máy và kubectl để gọi API. Bài dùng bộ binary v1.37.0 lưu sẵn trong mạng nội bộ, không cần apt.',[
 C('Kiểm tra môi trường','hostname; ip -4 addr show eth0\nsystemctl is-active containerd\ncat /proc/sys/net/ipv4/ip_forward\nls /opt/cka','Tên máy phải là kadm-cp. containerd ở trạng thái active và IP forwarding bằng 1. Trên máy thật cần chuẩn bị các phần này trước.'),
 ...W('Xác minh và cài',install,'sha256sum kiểm tra tệp cài đặt. install sao chép binary với quyền chạy. enable cho phép kubelet chạy khi khởi động. Kubelet chưa có cấu hình cụm cho tới khi init hoặc join.')
],names.map(n=>n+' có đủ ba binary đúng phiên bản, kubelet đã bật và containerd hoạt động')),
lesson('Cấu hình kubeadm',a,'Xác định IP của API server và dải địa chỉ Pod trước khi tạo cụm. Các máy dùng mạng Docker riêng 172.29.244.0/24. Pod dùng 10.244.0.0/16.',[
 C('Xem tài nguyên có sẵn','kubeadm config images list --kubernetes-version v1.37.0\ncrictl images','Các image cần thiết được nạp sẵn vào containerd. Không cần truy cập registry trong lab.'),
 C('Tạo init.yaml',cfg,'InitConfiguration áp dụng cho máy đầu tiên. ClusterConfiguration mô tả cả cụm. KubeletConfiguration dùng systemd và cgroup riêng trong Docker. Trong lab WSL, failSwapOn: false cho kubelet khởi động khi có swap. maxPerCore: 0 giữ nguyên giới hạn conntrack của máy chủ, tránh lỗi quyền khi chạy kube-proxy.'),
 C('Kiểm tra trước khi cài','kubeadm config validate --config /root/init.yaml\nkubeadm init phase preflight --config /root/init.yaml','Cảnh báo swap trong WSL có thể xuất hiện. Dừng lại nếu có ERROR. Không chạy swapoff trên máy Windows hoặc Docker Desktop.')
],['Tệp init.yaml hợp lệ cho kubeadm','Đúng địa chỉ, phiên bản, dải Pod và cấu hình kubelet']),
lesson('Khởi tạo control plane',a,'Dựng API server, scheduler, controller manager và etcd trên kadm-cp. Chỉ chạy init một lần, trên control plane.',[
 C('Khởi tạo',init,'Đợi đến khi thấy thông báo khởi tạo thành công. Nếu lệnh đang chạy, không bấm lại. Các cờ skip chỉ ẩn token và khóa trên màn hình.'),
 C('Cấu hình kubectl',kube,'admin.conf là thông tin quản trị. Chỉ sao chép trong node lab. Node có thể NotReady trước khi cài CNI.'),
 C('Kiểm tra các thành phần','ls /etc/kubernetes/manifests\nkubectl get --raw=/readyz; echo\nkubectl get pods -n kube-system','API phải trả ok. CoreDNS Pending lúc này thường do chưa có mạng Pod.')
],['API server phản hồi bằng kubeconfig vừa tạo','Có đầy đủ bốn static Pod của control plane']),
lesson('Cài mạng Pod',a,'CNI cấu hình mạng cho Pod. Cụm này dùng Kindnet với dải Pod khớp init.yaml. Không cài thêm CNI thứ hai.',[
 C('Xem dải IP và áp dụng', 'grep -A1 POD_SUBNET /opt/cka/kindnet.yaml\n'+cni,'DaemonSet kindnet tạo cấu hình mạng trên từng node. Nếu quá thời gian, kiểm tra trạng thái trước khi làm tiếp.'),
 C('Xác nhận node','kubectl get nodes -o wide\nkubectl get ds -n kube-system','Control plane cần Ready. CoreDNS có thể cần worker để được lập lịch.')
],['DaemonSet kindnet sẵn sàng trên control plane','kadm-cp đã Ready']),
lesson('Ghép hai worker',a,'Mỗi worker dùng kubeadm join để đăng ký với API server. Lệnh chứa token tạm thời và mã băm CA của riêng cụm này.',[
 C('Tạo lệnh join','kubeadm token create --ttl 30m --print-join-command','Bôi đen và sao chép toàn bộ dòng bắt đầu bằng kubeadm join, kể cả phần bị xuống dòng trên màn hình. Không chia sẻ token.'),
 S(w1,'Nối worker thứ nhất',null,'Chuyển sang kadm-w1. Dán dòng vừa sao chép bằng Ctrl+V rồi Enter. Đợi thông báo node đã tham gia cụm. Không chạy init tại đây.'),
 S(w2,'Nối worker thứ hai',null,'Dán cùng lệnh vào kadm-w2 và Enter. Nếu token đã hết hạn, tạo lại ở kadm-cp.'),
 C('Xem cả ba máy','kubectl wait --for=condition=Ready nodes --all --timeout=120s\nkubectl get nodes -o wide\nkubectl -n kube-system get pods -o wide','Cần thấy ba dòng Ready. Worker có thể hiển thị ROLES là <none>, vì chưa có nhãn vai trò.')
],['kadm-w1 đăng ký và Ready','kadm-w2 đăng ký và Ready','CoreDNS và mạng đã hoạt động trên cụm ba node']),
lesson('Gắn nhãn node',b,'Tạo hai nhóm worker để định tuyến workload. Nhãn pool mô tả nhóm máy, nhãn vai trò giúp đọc danh sách node.',[
 C('Đặt nhãn','kubectl label node kadm-w1 pool=blue node-role.kubernetes.io/worker=worker --overwrite\nkubectl label node kadm-w2 pool=green node-role.kubernetes.io/worker=worker --overwrite','--overwrite cho phép sửa lại nhãn cũ. Không đổi nhãn của control plane.'),
 C('Lọc theo nhóm','kubectl get nodes -L pool\nkubectl get nodes -l pool=green','Lệnh thứ hai chỉ được trả về kadm-w2.')
],['Worker 1 thuộc blue và có nhãn worker','Worker 2 thuộc green và có nhãn worker']),
lesson('Trải Pod trên hai máy',b,'Chạy bốn bản sao Nginx và phân phối theo hostname. ScheduleAnyway ưu tiên cân bằng nhưng vẫn cho phép dồn Pod khi một worker được bảo trì.',[
 C('Tạo workload',shop,'selector của constraint phải trùng nhãn app=web. IfNotPresent dùng image đã có trên node.'),
 C('Xem nơi Pod đang chạy','kubectl rollout status deploy/web --timeout=120s\nkubectl get pods -l app=web -o wide','Đọc cột NODE. Cả hai worker đều cần có Pod. Nếu còn lệch về một phía, kiểm tra taint và trạng thái SchedulingDisabled rồi rollout restart deployment/web.')
],['Deployment web có 4 replica Nginx Ready và cấu hình phân bố','Có Pod Ready trên cả hai worker']),
lesson('Giữ ứng dụng sẵn sàng',b,'Tạo PodDisruptionBudget (PDB) để giới hạn số Pod bị gián đoạn khi bảo trì chủ động qua Eviction API. PDB không ngăn sự cố máy hỏng đột ngột.',[
 C('Đặt mức tối thiểu','kubectl create pdb web-budget --selector=app=web --min-available=3','Với 4 Pod khỏe và minAvailable=3, tại thời điểm đầu chỉ một Pod có thể bị đẩy đi chủ động.'),
 C('Đọc ngân sách','kubectl get pdb web-budget\nkubectl describe pdb web-budget','Đợi ALLOWED DISRUPTIONS bằng 1 trước khi drain. Nếu bằng 0, kiểm tra số lượng Pod Ready.')
],['web-budget bảo vệ đúng app=web với minAvailable=3','Bốn Pod khỏe và còn ít nhất một lượt gián đoạn']),
lesson('Cordon một worker',c,'Chặn scheduler đặt Pod mới lên kadm-w1 trước khi bảo trì. Quan sát các Pod cũ vẫn ở nguyên máy.',[
 C('Chặn lập lịch','kubectl cordon kadm-w1\nkubectl get nodes','kadm-w1 phải hiện Ready,SchedulingDisabled. Máy vẫn chạy và trao đổi với API server.'),
 C('Kiểm tra workload cũ','kubectl get pods -l app=web -o wide --field-selector spec.nodeName=kadm-w1','Cordon không tự di chuyển Pod. Chờ hệ thống xác nhận bài đạt trước khi drain để lưu mốc này.')
],['kadm-w1 Ready nhưng ngừng nhận lịch mới','Pod web hiện có vẫn chạy trên kadm-w1']),
lesson('Drain an toàn',c,'Di chuyển workload đang chạy sang kadm-w2. Kubernetes phải tôn trọng PDB đã tạo. Bài chỉ dùng worker của cụm kubeadm mới.',[
 C('Rút workload khỏi worker','kubectl drain kadm-w1 --ignore-daemonsets --timeout=180s','Có thể thấy thông báo chờ PDB. Đợi Pod thay thế Ready. Không cần dùng --force hoặc bỏ qua cơ chế eviction.'),
 C('Xác nhận nơi chạy','kubectl rollout status deploy/web --timeout=120s\nkubectl get pods -A -o wide --field-selector spec.nodeName=kadm-w1\nkubectl get pods -l app=web -o wide','Pod DaemonSet như kindnet và kube-proxy vẫn ở worker 1. Bốn Pod web phải ở worker 2.')
],['kadm-w1 vẫn cordon, đã hết Pod ứng dụng','Bốn Pod web Ready ở kadm-w2, PDB vẫn còn']),
lesson('Bảo trì và uncordon',c,'Khởi động lại kubelet trên worker đã rút workload. Sau đó mở lại lập lịch và chủ động phân phối lại ứng dụng.',[
 S(w1,'Khởi động lại kubelet','systemctl restart kubelet\nsystemctl is-active kubelet\njournalctl -u kubelet -n 6 --no-pager','Đợi dịch vụ active. Chỉ chạy trên kadm-w1 sau khi drain.'),
 C('Mở lại lập lịch','kubectl wait --for=condition=Ready node/kadm-w1 --timeout=90s\nkubectl uncordon kadm-w1\nkubectl get nodes','Uncordon cho phép đặt Pod mới, không tự cân bằng các Pod đã chạy.'),
 C('Phân phối lại','kubectl rollout restart deployment/web\nkubectl rollout status deployment/web --timeout=180s\nkubectl get pod -l app=web -o wide','Đợi toàn bộ Pod cũ kết thúc. Dùng cột NODE để kiểm tra workload đã trở lại cả hai máy.')
],['Kubelet của worker 1 đã khởi động lại sau mốc drain','Cả hai worker Ready và có thể nhận Pod','Ứng dụng hoạt động lại trên cả hai máy']),
lesson('Taint và toleration',c,'Dành worker 2 cho workload phù hợp. NoSchedule chặn việc đặt Pod mới không có toleration. Các Pod đã chạy vẫn ở lại.',[
 C('Đặt taint','kubectl taint node kadm-w2 dedicated=labs:NoSchedule --overwrite','Taint đẩy các Pod không phù hợp ra khỏi danh sách ứng viên khi lập lịch.'),
 C('Tạo Pod chuyên dụng',reserved,'Toleration cho phép Pod vào node. nodeSelector pool=green mới là điều kiện chọn đúng máy.'),
 C('Kiểm tra đích','kubectl wait --for=condition=Ready pod/reserved --timeout=90s\nkubectl get pod reserved -o wide','Xác nhận tên node là kadm-w2. Chờ bài đạt trước khi gỡ taint.')
],['Taint dedicated=labs:NoSchedule ở worker 2','Pod reserved có selector, toleration và chạy đúng máy']),
lesson('Kiểm tra sau bảo trì',c,'Trả cụm về trạng thái dùng chung và xác nhận có đường mạng giữa hai worker bằng yêu cầu HTTP từ Pod thật.',[
 C('Gỡ taint, mở Service','kubectl taint node kadm-w2 dedicated=labs:NoSchedule-\nkubectl expose deploy web --name=web-internal --port=80 --target-port=80','Nếu chạy lại, thông báo taint không còn hoặc Service đã tồn tại là bình thường.'),
 C('Kiểm tra DNS và Service','kubectl exec reserved -- wget -T 5 -qO- http://web-internal | head','Bạn cần thấy trang Welcome to nginx. Lệnh dùng DNS của cụm.'),
 C('Gọi trực tiếp một Pod trên worker 1',`ip=$(kubectl get pod -l app=web --field-selector=spec.nodeName=kadm-w1 -o jsonpath='{.items[0].status.podIP}')
echo "$ip"
kubectl exec reserved -- wget -T 5 -qO- "http://$ip" | head`,'Nguồn là reserved trên worker 2. Đích là Pod web trên worker 1. Nút chấm sẽ tự gửi lại cả hai yêu cầu để xác minh.')
],['Ba node Ready, hai worker mở lịch và đã gỡ taint','Truy cập web-internal qua DNS thành công','HTTP từ worker 2 tới IP Pod ở worker 1 thành công'])
]
async function probe(n,cmd){return shell(n,cmd,14000).catch(()=>'')}
const matches=(o,k,v)=>o?.metadata?.labels?.[k]===v
const isReady=o=>!!o?.status?.conditions?.some(x=>x.type==='Ready'&&x.status==='True')
export async function gradeMulti(i,record){
 const cb=(...passed)=>passed.map(Boolean)
 const check=async(n,s)=>(await probe(n,s+' && echo PASS'))==='PASS'
 if(i===0)return Promise.all(names.map(n=>check(n,"cd /usr/bin && sha256sum -c /opt/cka/SHA256SUMS --status && systemctl is-enabled --quiet kubelet && systemctl is-active --quiet containerd && test $(cat /proc/sys/net/ipv4/ip_forward) = 1")))
 if(i===1){
  const src=await probe(cp,'cat /root/init.yaml')
  return cb(await check(cp,'kubeadm config validate --config /root/init.yaml >/dev/null 2>&1'),['172.29.244.10','10.244.0.0/16','10.108.0.0/16','v1.37.0','failSwapOn:false','maxPerCore:0','cgroupDriver:systemd'].every(v=>src.replace(/\s/g,'').includes(v)))
 }
 if(i===2)return cb((await probe(cp,'kubectl --request-timeout=6s get --raw=/readyz'))==='ok',await check(cp,'for m in kube-apiserver kube-scheduler kube-controller-manager etcd; do test -s /etc/kubernetes/manifests/$m.yaml || exit 1; done'))
 const snapshot=await probe(cp,'kubectl --request-timeout=7s get nodes,pods,deploy,pdb,ds,services -A -o json')
 if(!snapshot)return course[i].criteria.map(()=>false)
 const items=JSON.parse(snapshot).items.filter(x=>!x.metadata.deletionTimestamp)
 const get=(k,name,ns='default')=>items.find(x=>x.kind===k&&x.metadata.name===name&&(x.metadata.namespace||'default')===ns)
 const [ctrl,one,two]=names.map(n=>get('Node',n))
 const kindnet=get('DaemonSet','kindnet','kube-system')
 const dns=get('Deployment','coredns','kube-system')
 const d=get('Deployment','web'), budget=get('PodDisruptionBudget','web-budget')
 const pods=items.filter(p=>p.kind==='Pod'&&p.metadata.namespace==='default')
 const web=pods.filter(p=>matches(p,'app','web')&&isReady(p)&&p.spec.containers.some(c=>c.image.endsWith('nginx:alpine')))
 const on=n=>web.filter(p=>p.spec.nodeName===n)
 const balanced=web.length===4&&on(w1).length>=1&&on(w2).length>=1&&d?.spec.replicas===4&&d.status.updatedReplicas===4&&d.status.readyReplicas===4
 const tainted=two?.spec.taints?.some(t=>t.key==='dedicated'&&t.value==='labs'&&t.effect==='NoSchedule')
 const protectedWeb=budget?.spec?.minAvailable===3&&budget.spec.selector?.matchLabels?.app==='web'
 const cordoned=one?.spec.unschedulable
 const enabled=[one,two].every(n=>isReady(n)&&!n.spec.unschedulable)
 const reservedPod=get('Pod','reserved')
 switch(i){
  case 3:return cb(kindnet?.status.numberReady>=1,isReady(ctrl))
  case 4:return cb(isReady(one),isReady(two),isReady(ctrl)&&dns?.status.readyReplicas>=1&&kindnet?.status.numberReady===3)
  case 5:return [one,two].map((n,i)=>matches(n,'pool',i?'green':'blue')&&'node-role.kubernetes.io/worker' in n.metadata.labels)
  case 6:return cb(d?.spec.replicas===4&&d.status.readyReplicas===4&&web.length===4&&d.spec.template.spec.topologySpreadConstraints?.some(t=>t.topologyKey==='kubernetes.io/hostname'&&t.whenUnsatisfiable==='ScheduleAnyway'&&t.maxSkew===1&&t.labelSelector?.matchLabels?.app==='web'),balanced)
  case 7:return cb(protectedWeb,protectedWeb&&budget.status?.currentHealthy===4&&budget.status.disruptionsAllowed>=1)
  case 8:return cb(cordoned&&isReady(one),cordoned&&on(w1).length>0)
  case 9:{
   const ok=cordoned&&isReady(one)&&!pods.some(p=>p.spec.nodeName===w1)
   const healthy=on(w2).length===4&&protectedWeb&&budget.status?.currentHealthy>=3
   if(ok&&healthy&&!record.invocation)record.invocation=await probe(w1,'systemctl show -p InvocationID --value kubelet')
   return cb(ok,healthy)
  }
  case 10:{
   const now=await probe(w1,'systemctl is-active --quiet kubelet && systemctl show -p InvocationID --value kubelet')
   return cb(record.invocation&&now&&now!==record.invocation,enabled,balanced)
  }
  case 11:return cb(tainted,isReady(reservedPod)&&reservedPod.spec.nodeName===w2&&reservedPod.spec.nodeSelector?.pool==='green'&&reservedPod.spec.tolerations?.some(t=>t.key==='dedicated'&&t.effect==='NoSchedule'&&t.value==='labs'))
  case 12:{
   const ip=on(w1)[0]?.status.podIP
   const test=async host=>reservedPod?.spec.nodeName===w2&&await check(cp,'kubectl exec reserved -- wget -T 5 -qO- http://'+host+' | grep -qi "welcome to nginx"')
   return cb(enabled&&isReady(ctrl)&&!tainted&&balanced,!!get('Service','web-internal')&&await test('web-internal'),/^10\.244\.\d+\.\d+$/.test(ip)&&await test(ip))
  }
  default:throw Error('Lab không hợp lệ')
 }
}
