import {sh} from './rescue-engine.mjs'
export const labs=[]
function add(topic,title,q,prepare,steps,fix=true){
 labs.push({id:labs.length+1,topic,title,q,prepare,steps,fix})
}
const gw='Gateway API'
const setup=`kubectl apply --server-side -f /opt/cka/gateway.yaml
systemd-run --unit=traefik --setenv=KUBECONFIG=/etc/kubernetes/admin.conf /usr/local/bin/traefik --entrypoints.web.address=:8080 --providers.kubernetesgateway=true
kubectl create deployment web --image=nginx:alpine
kubectl expose deployment web --port=80
kubectl rollout status deploy/web --timeout=90s
kubectl apply -f - <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: edge
spec:
  controllerName: traefik.io/gateway-controller
EOF
kubectl wait gatewayclass/edge --for=condition=Accepted --timeout=45s`
const gateway=`kubectl apply -f - <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: front
spec:
  gatewayClassName: edge
  listeners:
  - name: web
    protocol: HTTP
    port: 8080
EOF`
const route=`kubectl apply -f - <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: shop
spec:
  hostnames: [shop.test]
  parentRefs:
  - name: front
  rules:
  - backendRefs:
    - name: web
      port: 80
EOF`
const test="curl -fsS -H 'Host: shop.test' http://127.0.0.1:8080/"
const traffic=['Nhận trang nginx qua shop.test',test+" | grep -qi 'welcome to nginx'",test]
const listener=['Gateway front nhận HTTP trên 8080',`kubectl get gateway front -o json | jq -e '.spec.gatewayClassName=="edge" and any(.spec.listeners[]; .protocol=="HTTP" and .port==8080)'`,gateway]
const linked=['Route shop gắn với front',`kubectl get httproute shop -o json | jq -e '(.spec.hostnames|index("shop.test")!=null) and any(.status.parents[]; .parentRef.name=="front" and any(.conditions[]; .type=="Accepted" and .status=="True"))'`,route]
add(gw,'Mở listener cho cửa hàng','Traefik quản lý GatewayClass edge. Route shop đã có nhưng thiếu điểm nhận lưu lượng. Dựng Gateway front ở default. Listener nhận kết nối, HTTPRoute mới chọn dịch vụ đích.',setup+'\n'+route,[listener,['Gateway được lập trình', 'kubectl wait gateway/front --for=condition=Programmed --timeout=1s','kubectl describe gateway front'],traffic],false)
add(gw,'Định tuyến theo hostname','Tạo HTTPRoute shop cho shop.test qua front đến Service web cổng 80 ở default. Parent nhận route và backend phân giải được là hai điều kiện riêng.',setup+'\n'+gateway,[linked,['Dịch vụ web nhận cổng 80',`kubectl get httproute shop -o json | jq -e 'any(.spec.rules[].backendRefs[]; .name=="web" and .port==80)'`,'kubectl describe svc web'],traffic],false)
add(gw,'Khắc phục lỗi backend','Gateway đã nhận route nhưng cửa hàng không trả trang nginx. Đọc trạng thái và so sánh cổng Service với backendRefs. Giữ tên shop, front và web.',setup+'\n'+gateway+'\n'+route.replace('port: 80','port: 9999'),[
 ['Đúng cổng backend',`kubectl get httproute shop -o json | jq -e '.spec.rules[0].backendRefs[0].port==80'`,`kubectl describe httproute shop
kubectl get svc web
kubectl patch httproute shop --type=json -p='[{"op":"replace","path":"/spec/rules/0/backendRefs/0/port","value":80}]'`],
 ['Tham chiếu hợp lệ',`kubectl get httproute shop -o json | jq -e 'any(.status.parents[].conditions[]; .type=="ResolvedRefs" and .status=="True")'`,'kubectl describe httproute shop'],traffic])
export async function grade(l){
 const result=await sh("set -o pipefail\nkubectl(){ command kubectl --request-timeout=3s \"$@\"; }\n"+l.steps.map(([,cmd])=>'if ( '+cmd+' ) >/dev/null 2>&1; then echo GOOD; else echo BAD; fi').join('\n'))
 return result.trim().split(/\s+/).map(s=>s==='GOOD')
}
const runtime='containerd · CRI'
const cri=['CRI phản hồi và RuntimeReady',"crictl info | jq -e 'any(.status.conditions[]; .type==\"RuntimeReady\" and .status==true)'",'crictl info']
const running=['API server chạy trong runtime','test -n "$(crictl ps -q --name kube-apiserver)"','crictl ps']
add(runtime,'Sai socket của crictl','kubectl vẫn chạy nhưng crictl không kết nối được. Sửa endpoint mặc định trong /etc/crictl.yaml. CRI là giao diện kubelet dùng để yêu cầu runtime quản lý container.',"echo 'runtime-endpoint: unix:///run/broken.sock' > /etc/crictl.yaml",[
 ['Chọn socket containerd',"grep -Eq '^runtime-endpoint: +unix://(/var)?/run/containerd/containerd.sock$' /etc/crictl.yaml",`ls /run/containerd/
echo 'runtime-endpoint: unix:///run/containerd/containerd.sock' > /etc/crictl.yaml`],cri,running])
add(runtime,'Gỡ khóa dịch vụ runtime','containerd bị mask trong systemd. Kiểm tra trạng thái systemd rồi khôi phục dịch vụ. Mask chặn cả yêu cầu start trực tiếp, khác với disable chỉ bỏ khởi động tự động.',`mkdir -p /usr/lib/systemd/system
mv /etc/systemd/system/containerd.service /usr/lib/systemd/system/containerd.service
systemctl daemon-reload
systemctl mask --now containerd`,[
 ['Gỡ mask',`test "$(systemctl show containerd -p LoadState --value)" = loaded`,'systemctl is-enabled containerd\nsystemctl unmask containerd'],
 ['Khởi động containerd','systemctl is-active containerd','systemctl start containerd'],cri])
add(runtime,'Sửa cấu hình khiến daemon dừng','Đọc journal và kiểm tra cú pháp TOML. Khôi phục cấu hình gốc từ /root/hold, giữ SystemdCgroup bật để nhất quán với kubelet. Restart để nạp lại cấu hình trên đĩa.',`mkdir -p /root/hold
cp /etc/containerd/config.toml /root/hold/
echo '[bad' >> /etc/containerd/config.toml
systemctl restart containerd || true
sleep 2`,[
 ['Cấu hình nạp được và dùng systemd','containerd config dump | grep "SystemdCgroup = true"',`journalctl -u containerd -n 15
cp /root/hold/config.toml /etc/containerd/config.toml`],
 ['Dịch vụ active','systemctl is-active containerd','systemctl reset-failed containerd\nsystemctl restart containerd'],cri])
for(const [component,title,why,seedCmd,probe,hint] of [
 ['scheduler','Pod bị kẹt Pending','Scheduler chọn node. Hãy kiểm tra Pod probe và thư mục /root/hold, đưa static Pod trở lại để workload được xếp lịch.','kubectl run probe --image=nginx:alpine','kubectl wait pod/probe --for=condition=Ready --timeout=1s','kubectl describe pod probe'],
 ['controller-manager','Deployment không sinh Pod','Deployment probe cần 2 replica. Controller phải tạo ReplicaSet và Pod trước khi scheduler có việc. So sánh các manifest với bản trong /root/hold.','kubectl create deploy probe --replicas=2 --image=nginx:alpine',`kubectl get deploy probe -o json | jq -e '.status.availableReplicas==2'`,'kubectl get deploy,rs,pod'],
 ['apiserver','API mất kết nối etcd','kubectl không còn phản hồi. Đọc log bằng crictl, kiểm tra cổng etcd và đối chiếu với bản sao trong /root/hold. Kubelet theo dõi manifest cục bộ ngay cả khi API bị lỗi.',':','kubectl get --raw=/readyz | grep -q ok','kubectl get --raw=/readyz']
]){
 const name='kube-'+component,file='/etc/kubernetes/manifests/'+name+'.yaml'
 const backup='/root/hold/'+name+'.yaml'
 const change=component==='scheduler'?'mv '+file+' '+backup:'cp '+file+' '+backup+'\nsed -i '+(component==='apiserver'?"'s/:2379/:2399/g' ":"'s@--kubeconfig=/etc/kubernetes/controller-manager.conf@--kubeconfig=/bad.conf@' ")+file
 const test=component==='scheduler'?'test -s '+file:component==='apiserver'?'grep -q ":2379" '+file:'grep -q -- "--kubeconfig=/etc/kubernetes/controller-manager.conf" '+file
 add('Control Plane',title,why,`mkdir -p /root/hold
old=$(crictl ps -q --name ${name})
${change}
for i in {1..50}; do if ! crictl ps -q --name ${name} | grep -Fxq "$old"; then break; fi; sleep 1; done
! crictl ps -q --name ${name} | grep -Fxq "$old" || exit 1
${seedCmd}`,[
 ['Sửa manifest '+name,test,'crictl ps -a --name '+name+'\ncp '+backup+' '+file],
 ['Static Pod sẵn sàng','kubectl -n kube-system wait pod/'+name+'-cka-rescue --for=condition=Ready --timeout=1s && test -n "$(crictl ps -q --name '+name+')"','crictl ps --name '+name],
 ['Kiểm tra chức năng',probe,hint]])
}
const et='etcd · Phục hồi'
const ctl='etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt --key=/etc/kubernetes/pki/etcd/healthcheck-client.key'
const seed=`mkdir -p /backup /root/hold
kubectl create configmap ledger --from-literal=version=gold
kubectl get configmap ledger -o jsonpath='{.metadata.uid}' > /backup/uid`
const save=seed+'\n'+ctl+' snapshot save /backup/seed.db'
const valid=dir=>'test -s '+dir+'/member/snap/db && grep -aFq -f /backup/uid '+dir+'/member/snap/db'
add(et,'Sao lưu trực tuyến bằng mTLS','Lưu dữ liệu đang chạy vào /backup/cluster.db. Chứng chỉ client cho phép kết nối etcd nội bộ. Bản sao phải chứa ConfigMap ledger và chỉ root được đọc.',seed,[
 ['Snapshot có dữ liệu ledger',"test -s /backup/cluster.db && grep -aFq -f /backup/uid /backup/cluster.db",ctl+' endpoint health\n'+ctl+' snapshot save /backup/cluster.db'],
 ['Đọc được revision và số khóa',`etcdutl snapshot status /backup/cluster.db -w json | jq -e '.revision>0 and .totalKey>0'`,'etcdutl snapshot status /backup/cluster.db -w table'],
 ['Quyền tệp 600','test "$(stat -c %a /backup/cluster.db)" = 600','chmod 600 /backup/cluster.db']],false)
add(et,'Diễn tập khôi phục ngoại tuyến','Dùng /backup/seed.db dựng data directory ở /var/lib/restore-test, ghi bảng trạng thái snapshot vào /backup/status.txt. Không thay đổi etcd đang chạy. WAL lưu nhật ký ghi trước, còn snap/db chứa dữ liệu.',save,[
 ['Ghi báo cáo revision',"grep -qi REVISION /backup/status.txt && grep -Eq '[0-9]+' /backup/status.txt",'etcdutl snapshot status /backup/seed.db -w table > /backup/status.txt'],
 ['Khôi phục đúng ledger',valid('/var/lib/restore-test'),'etcdutl snapshot restore /backup/seed.db --data-dir=/var/lib/restore-test'],
 ['Có WAL và cụm vẫn khỏe','test -s /var/lib/restore-test/member/wal/*.wal && kubectl get --raw=/readyz','ls /var/lib/restore-test/member/wal\nkubectl get --raw=/readyz']],false)
add(et,'Cứu cụm sau khi xóa nhầm','ConfigMap ledger đã mất. Khôi phục từ /backup/seed.db, giữ dữ liệu cũ ở /var/lib/etcd.old. Dừng các tiến trình ghi trước khi đổi thư mục. Tăng revision và đánh dấu compact để các watcher tải lại dữ liệu. Chỉ áp dụng cho node đơn của bài này.',save+'\nkubectl delete cm ledger',[
 ['Giữ bản dữ liệu cũ','test -s /var/lib/etcd.old/member/snap/db',`systemctl stop kubelet
crictl stop $(crictl ps -q --name kube-apiserver)
crictl stop $(crictl ps -q --name etcd)
mv /var/lib/etcd /var/lib/etcd.old`],
 ['Khôi phục dữ liệu với revision mới',valid('/var/lib/etcd')+' && '+ctl+" endpoint status -w json | jq -e '.[0].Status.header.revision>=1000000000'",`etcdutl snapshot restore /backup/seed.db --name cka-rescue --initial-cluster cka-rescue=https://172.30.248.10:2380 --initial-advertise-peer-urls https://172.30.248.10:2380 --data-dir /var/lib/etcd --bump-revision 1000000000 --mark-compacted
systemctl start kubelet`],
 ['API khỏe và ledger giữ UID ban đầu',`kubectl get --raw=/readyz && kubectl get cm ledger -o json | jq -e --arg uid "$(cat /backup/uid)" '.metadata.uid==$uid and .data.version=="gold"'`,'kubectl get --raw=/readyz\nkubectl get cm ledger -o yaml']])
