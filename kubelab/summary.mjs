import fs from 'node:fs'

// Curated CKA Vietnamese key takeaways for core lessons (keyed by video ID).
const CURATED = {
  '01.01': {
    overview: 'Tổng quan lộ trình học CKA từ kiến trúc lõi đến thực hành thực tế và thi thử.',
    points: [
      'Khóa học đi theo đúng đề cương CNCF CKA: Kiến trúc, Lập lịch, Quản lý vòng đời, Bảo trì cụm, Bảo mật, Lưu trữ, Mạng và Xử lý sự cố.',
      'CKA là kỳ thi 100% thực hành trên terminal — vừa hiểu lý thuyết vừa gõ lệnh thành thạo mới đạt điểm cao.'
    ],
    examTip: 'Đừng chỉ xem video; làm đủ các bài lab kèm theo để nhớ cờ lệnh kubectl và cấu trúc YAML.'
  },
  '01.02': {
    overview: 'Cấu trúc kỳ thi CKA, cách chấm điểm và chiến lược làm bài.',
    points: [
      'Thi trực tuyến 2 giờ, thực hành hoàn toàn trên cụm Kubernetes thật (tự gõ lệnh, chấm kết quả trên cụm).',
      'Được phép mở tài liệu chính thức kubernetes.io/docs trong lúc thi — biết cách tra nhanh sẽ tiết kiệm rất nhiều thời gian.',
      'Trọng số cao nhất là Troubleshooting (30%), Cluster Architecture (25%) và Services & Networking (20%).'
    ],
    examTip: 'Luôn kiểm tra đúng context (kubectl config use-context) trước mỗi câu hỏi thi.'
  },
  '02.03': {
    overview: 'Kiến trúc tổng thể một cụm Kubernetes gồm Control Plane và các Worker Node.',
    points: [
      'Control Plane (Master) điều phối toàn cụm: kube-apiserver, etcd, kube-scheduler và kube-controller-manager.',
      'Worker Node chạy ứng dụng thực tế: kubelet, container runtime (containerd) và kube-proxy.',
      'Mọi thành phần đều giao tiếp qua kube-apiserver — không thành phần nào nói chuyện trực tiếp với etcd ngoài API server.'
    ],
    examTip: 'Nhớ rõ vai trò 4 thành phần Control Plane và 3 thành phần Worker để khoanh vùng nhanh khi debug.'
  },
  '02.04': {
    overview: 'Mối quan hệ giữa Docker, containerd, CRI và 3 công cụ CLI (ctr, nerdctl, crictl).',
    points: [
      'CRI (Container Runtime Interface) là chuẩn giao tiếp chung giúp Kubernetes dùng nhiều runtime (containerd, CRI-O) mà không phụ thuộc riêng Docker.',
      'dockershim đã bị gỡ từ Kubernetes v1.24 — hiện dùng trực tiếp containerd (hoặc CRI-O).',
      'ctr là CLI đi kèm containerd nhưng rất thô, chỉ dùng cho debug cơ bản; nerdctl giống Docker CLI đầy đủ tính năng (compose, build, encrypt); crictl là CLI chính thức của cộng đồng Kubernetes dùng cho mọi runtime chuẩn CRI.'
    ],
    commands: ['crictl pull busybox', 'crictl images', 'crictl ps -a', 'crictl exec -i -t <id> ls', 'crictl logs <id>'],
    examTip: 'Trong kỳ thi CKA, khi API server chết và kubectl không chạy được, dùng crictl ps -a và crictl logs để debug container trên node!'
  },
  '02.05': {
    overview: 'Hiểu đúng về việc gỡ bỏ dockershim khỏi Kubernetes.',
    points: [
      'Kubernetes chỉ bỏ dockershim (lớp cầu nối với Docker Engine), KHÔNG bỏ hỗ trợ Docker image chuẩn OCI.',
      'Image build bằng Docker vẫn chạy bình thường 100% trên containerd và CRI-O.'
    ],
    examTip: 'Không cần cài Docker Engine trên node sản xuất Kubernetes — chỉ cần containerd.'
  },
  '02.06': {
    overview: 'Nguyên lý hoạt động của etcd — cơ sở dữ liệu dạng Key-Value phân tán.',
    points: [
      'etcd lưu dữ liệu dạng cặp Key–Value, nhất quán cao và tốc độ nhanh, lắng nghe mặc định ở cổng 2379.',
      'etcdctl là công cụ dòng lệnh để đọc/ghi và sao lưu etcd; luôn dùng API version 3 (ETCDCTL_API=3).'
    ],
    commands: ['ETCDCTL_API=3 etcdctl put key1 value1', 'ETCDCTL_API=3 etcdctl get key1', 'etcdctl version'],
    examTip: 'Nhớ cổng mặc định của etcd là 2379 (client) và 2380 (peer giữa các thành viên HA).'
  },
  '02.07': {
    overview: 'Cách etcd lưu toàn bộ trạng thái cụm Kubernetes và cách truy vấn bằng etcdctl.',
    points: [
      'Mọi tài nguyên Kubernetes (Nodes, Pods, Configs, Secrets, RBAC...) đều lưu dưới cây khóa /registry trong etcd.',
      'Trên cụm cài bằng kubeadm, etcd chạy như Static Pod trong kube-system; khi gọi etcdctl phải truyền đủ 3 chứng chỉ TLS (--cacert, --cert, --key) và --endpoints.'
    ],
    commands: ['ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=... --cert=... --key=... get / --prefix --keys-only'],
    examTip: 'Lấy chính xác đường dẫn --cacert, --cert, --key từ tệp /etc/kubernetes/manifests/etcd.yaml khi làm bài backup/restore etcd.'
  },
  '02.09': {
    overview: 'Kube-API Server là cửa ngõ trung tâm tiếp nhận và xử lý mọi yêu cầu trong Kubernetes.',
    points: [
      'Quy trình xử lý yêu cầu tạo Pod: Xác thực (Authenticate) → Phân quyền (Authorize) → Validate → Ghi vào etcd → Thông báo cho Scheduler & Kubelet.',
      'Chỉ duy nhất kube-apiserver giao tiếp trực tiếp với etcd; mọi thành phần khác đều gọi qua API server (cổng 6443).',
      'Trên cụm kubeadm, cấu hình nằm ở /etc/kubernetes/manifests/kube-apiserver.yaml.'
    ],
    commands: ['cat /etc/kubernetes/manifests/kube-apiserver.yaml', 'kubectl get pods -n kube-system'],
    examTip: 'Nếu kubectl báo connection refused cổng 6443, kiểm tra ngay manifest kube-apiserver.yaml và log container bằng crictl.'
  },
  '02.10': {
    overview: 'Kube Controller Manager chạy các vòng lặp điều khiển giữ trạng thái thực tế khớp với trạng thái mong muốn.',
    points: [
      'Gộp nhiều controller trong 1 tiến trình: Node Controller, Replication Controller, Deployment, Endpoint, ServiceAccount, Job...',
      'Node Controller kiểm tra trạng thái node mỗi 5s, chờ 40s trước khi đánh dấu Unreachable và 5 phút trước khi đẩy Pod sang node khỏe.',
      'Cấu hình trên cụm kubeadm nằm ở /etc/kubernetes/manifests/kube-controller-manager.yaml.'
    ],
    commands: ['cat /etc/kubernetes/manifests/kube-controller-manager.yaml', 'ps -aux | grep kube-controller-manager'],
    examTip: 'Nếu Deployment không tạo ReplicaSet hoặc Pod không tự phục hồi, kiểm tra Pod kube-controller-manager trong kube-system.'
  },
  '02.11': {
    overview: 'Kube Scheduler quyết định Pod nào sẽ chạy trên Node nào phù hợp nhất.',
    points: [
      'Scheduler chỉ CHỌN node (ghi spec.nodeName), KHÔNG trực tiếp chạy container (đó là việc của kubelet).',
      'Chọn node qua 2 bước: Filter (lọc các node đủ CPU/RAM, khớp nodeSelector/affinity/taint) → Rank (chấm điểm 0–10 chọn node tối ưu nhất).'
    ],
    commands: ['cat /etc/kubernetes/manifests/kube-scheduler.yaml', 'kubectl get events --sort-by=.metadata.creationTimestamp'],
    examTip: 'Pod kẹt ở trạng thái Pending và không có cột NODE? Kiểm tra kube-scheduler có đang chạy không và xem Events (FailedScheduling).'
  },
  '02.12': {
    overview: 'Kubelet là "thuyền trưởng" chạy trực tiếp trên từng Worker Node (không chạy dạng Pod).',
    points: [
      'Kubelet đăng ký node với cụm, nhận yêu cầu tạo Pod từ API server, gọi container runtime (containerd) khởi chạy container và liên tục báo trạng thái về API server.',
      'Kubelet được cài như dịch vụ Linux systemd (không do kubeadm tạo thành Pod), kiểm tra bằng systemctl và journalctl.'
    ],
    commands: ['systemctl status kubelet', 'journalctl -u kubelet -n 50 --no-pager', 'ps -aux | grep kubelet'],
    examTip: 'Node chuyển sang NotReady là dấu hiệu kinh điển của lỗi kubelet hoặc containerd — SSH vào node đó và chạy systemctl status kubelet trước tiên!'
  },
  '02.13': {
    overview: 'Kube Proxy duy trì luật mạng trên từng node giúp các Service kết nối tới đúng Pod.',
    points: [
      'Pod Network cho phép mọi Pod liên lạc với nhau; Service là địa chỉ ảo (ClusterIP) ổn định đứng trước nhóm Pod.',
      'kube-proxy chạy dạng DaemonSet trên mọi node, theo dõi Service/Endpoint và tạo luật iptables (hoặc IPVS) để chuyển tiếp lưu lượng từ IP Service tới IP Pod thật.'
    ],
    commands: ['kubectl get daemonset -n kube-system', 'kubectl get pods -n kube-system | grep kube-proxy'],
    examTip: 'kube-proxy chạy dưới dạng DaemonSet trong kube-system — mỗi node luôn có 1 bản sao.'
  },
  '02.14': {
    overview: 'Pod là đơn vị triển khai nhỏ nhất trong Kubernetes, bọc lấy một hoặc nhiều container.',
    points: [
      'Kubernetes không chạy container trần mà bọc trong Pod; khi cần scale, ta thêm/bớt số lượng Pod (không nhét thêm container ứng dụng giống nhau vào 1 Pod).',
      'Các container trong cùng 1 Pod dùng chung không gian mạng (cùng IP, gọi nhau qua localhost) và chia sẻ được volume.'
    ],
    commands: ['kubectl run nginx --image=nginx', 'kubectl get pods -o wide', 'kubectl describe pod nginx'],
    examTip: 'Phân biệt nhanh: kubectl get pod xem tóm tắt, kubectl describe pod xem Events khi Pod lỗi.'
  },
  '02.15': {
    overview: 'Cấu trúc 4 trường bắt buộc của mọi tệp YAML trong Kubernetes.',
    points: [
      'Mọi manifest Kubernetes đều có 4 trường gốc: apiVersion, kind, metadata và spec.',
      'Pod dùng apiVersion: v1; metadata chứa name và labels (dạng dictionary); spec.containers là danh sách (dùng dấu gạch ngang -).',
      'YAML thụt lề bắt buộc bằng dấu cách (space), tuyệt đối không dùng Tab.'
    ],
    commands: ['kubectl create -f pod.yaml', 'kubectl apply -f pod.yaml', 'kubectl run nginx --image=nginx --dry-run=client -o yaml > pod.yaml'],
    examTip: 'Khi thi CKA, luôn dùng --dry-run=client -o yaml > file.yaml để sinh khung YAML chuẩn trong 3 giây thay vì gõ tay từ đầu!'
  },
  '02.21': {
    overview: 'ReplicaSet đảm bảo luôn duy trì đúng số lượng bản sao Pod đang chạy.',
    points: [
      'ReplicaSet dùng apiVersion: apps/v1 và bắt buộc có spec.selector.matchLabels khớp với spec.template.metadata.labels.',
      'Nếu 1 Pod bị chết hoặc xóa, ReplicaSet lập tức tạo Pod mới; dùng kubectl scale hoặc kubectl edit để tăng/giảm replicas.'
    ],
    commands: ['kubectl get rs', 'kubectl scale rs <name> --replicas=4', 'kubectl edit rs <name>'],
    examTip: 'Sửa image trong ReplicaSet KHÔNG tự cập nhật các Pod đang chạy cũ — phải xóa Pod cũ hoặc dùng Deployment.'
  },
  '02.24': {
    overview: 'Deployment quản lý ReplicaSet, hỗ trợ cập nhật mượt (rolling update) và hoàn tác (rollback).',
    points: [
      'Phân cấp quản lý: Deployment → ReplicaSet → Pod (apiVersion: apps/v1).',
      'Deployment giúp nâng cấp ứng dụng từng bước không downtime, tạm dừng/tiếp tục thay đổi và quay về phiên bản cũ khi có lỗi.'
    ],
    commands: ['kubectl create deployment app --image=nginx --replicas=3', 'kubectl get deploy,rs,pod', 'kubectl rollout status deploy/app'],
    examTip: 'Khi sửa replicas hãy sửa trên Deployment, không sửa trên ReplicaSet bên dưới.'
  },
  '02.29': {
    overview: 'Service cung cấp địa chỉ IP và tên DNS cố định để truy cập nhóm Pod có IP hay thay đổi.',
    points: [
      '3 loại Service chính: ClusterIP (nội bộ cụm, mặc định), NodePort (mở cổng 30000–32767 trên mọi node), LoadBalancer (gắn cân bằng tải cloud).',
      'Service tìm Pod thông qua selector khớp với labels của Pod; phân biệt 3 cổng: nodePort (ngoài node), port (cổng Service), targetPort (cổng container trong Pod).'
    ],
    commands: ['kubectl expose pod redis --port=6379 --name=redis-service', 'kubectl get svc', 'kubectl get endpoints'],
    examTip: 'Service có IP nhưng không truy cập được? Kiểm tra ngay kubectl get endpoints — nếu trống tức là selector sai hoặc Pod chưa Ready.'
  },
  '02.30': {
    overview: 'ClusterIP Service cho phép giao tiếp nội bộ giữa các tầng ứng dụng trong cụm.',
    points: [
      'ClusterIP là loại Service mặc định khi không ghi type.',
      'Các Pod khác gọi Service bằng tên (hoặc ClusterIP) qua cổng port; Service tự cân bằng tải ngẫu nhiên tới các Pod khớp selector.'
    ],
    commands: ['kubectl create service clusterip my-cs --tcp=5678:8080', 'kubectl expose deployment app --name=app-svc --port=8080 --target-port=80'],
    examTip: 'Nhớ: kubectl expose tự copy selector từ Deployment/Pod, còn kubectl create service clusterip mặc định đặt selector app=<tên-service>.'
  },
  '02.31': {
    overview: 'LoadBalancer Service cấp IP công khai thông qua bộ cân bằng tải của nhà cung cấp Cloud.',
    points: [
      'Trên cloud hỗ trợ (AWS, GCP, Azure), type: LoadBalancer tự tạo cân bằng tải bên ngoài định tuyến tới các node.',
      'Trên cụm tự dựng không có Cloud Controller Manager, LoadBalancer hoạt động tương tự NodePort và EXTERNAL-IP ở trạng thái <pending>.'
    ],
    examTip: 'Mọi LoadBalancer thực chất vẫn mở NodePort và ClusterIP bên dưới.'
  },
  '02.34': {
    overview: 'Namespace cô lập tài nguyên theo môi trường/nhóm ngay trong cùng một cụm Kubernetes.',
    points: [
      'Các namespace mặc định: default, kube-system (thành phần lõi), kube-public.',
      'Gọi Service cùng namespace dùng tên ngắn (db-service); gọi khác namespace dùng <svc>.<namespace>.svc.cluster.local.',
      'ResourceQuota giới hạn tổng CPU/RAM/số Pod cho từng namespace.'
    ],
    commands: ['kubectl get pods -n dev', 'kubectl get pods -A', 'kubectl config set-context --current --namespace=dev'],
    examTip: 'Khi thi CKA nhớ để ý đề bài có yêu cầu namespace cụ thể không — luôn thêm -n <namespace>.'
  },
  '02.37': {
    overview: 'So sánh cách làm Imperative (gõ lệnh trực tiếp) và Declarative (dùng tệp YAML + apply).',
    points: [
      'Imperative (run, create, expose, scale, edit): cực nhanh cho các tác vụ đơn giản và tiết kiệm thời gian khi thi CKA.',
      'Declarative (kubectl apply -f): dễ quản lý phiên bản bằng Git, tái sử dụng và phù hợp cho môi trường sản xuất.'
    ],
    commands: ['kubectl run nginx --image=nginx --dry-run=client -o yaml > pod.yaml', 'kubectl create deploy web --image=nginx --replicas=3 --dry-run=client -o yaml > deploy.yaml'],
    examTip: 'Công thức vàng CKA: dùng lệnh Imperative kèm --dry-run=client -o yaml để sinh tệp YAML nhanh, sửa nhẹ rồi apply!'
  },
  '02.39': {
    overview: 'Dùng kubectl explain để tra cấu trúc YAML trực tiếp trên terminal mà không cần nhớ thuộc lòng.',
    points: [
      'kubectl explain <resource>.<field> hiển thị mô tả, kiểu dữ liệu và các trường con chuẩn theo đúng phiên bản cụm đang thi.',
      'Thêm --recursive để xem nhanh toàn bộ cây thuộc tính.'
    ],
    commands: ['kubectl explain pod.spec.containers', 'kubectl explain deployment.spec --recursive | less'],
    examTip: 'Quên chính tả hoặc vị trí một trường YAML trong lúc thi? Dùng kubectl explain ngay lập tức!'
  },
  '02.42': {
    overview: 'Cơ chế hợp nhất 3 chiều của kubectl apply.',
    points: [
      'kubectl apply so sánh 3 bản: tệp cấu hình cục bộ, cấu hình đang chạy trên cụm và bản lưu gần nhất trong annotation last-applied-configuration.',
      'Nhờ đó apply biết chính xác trường nào cần thêm, sửa hoặc xóa bỏ khi bạn chỉnh tệp YAML.'
    ],
    commands: ['kubectl apply -f app.yaml', 'kubectl apply -f ./manifests/'],
    examTip: 'Không trộn lẫn kubectl create/replace với kubectl apply trên cùng một đối tượng nếu muốn giữ lịch sử last-applied-configuration chuẩn.'
  },
  '03.03': {
    overview: 'Lập lịch thủ công (Manual Scheduling) bằng trường spec.nodeName hoặc đối tượng Binding.',
    points: [
      'Nếu không có Scheduler, Pod sẽ ở Pending vì spec.nodeName bị trống.',
      'Khi tạo Pod mới có thể gán thẳng spec.nodeName: node01 trong YAML; nếu Pod đã tồn tại thì không sửa trực tiếp nodeName được mà phải gửi Binding object (hoặc xóa tạo lại).'
    ],
    commands: ['kubectl get pods -o wide', 'kubectl replace --force -f pod.yaml'],
    examTip: 'Gặp câu hỏi không có scheduler mà Pod kẹt Pending → kiểm tra spec.nodeName hoặc sửa kube-scheduler.'
  },
  '03.06': {
    overview: 'Labels (nhãn) và Selectors (bộ lọc) là cách Kubernetes phân loại và liên kết các đối tượng.',
    points: [
      'Labels là cặp key: value gắn trong metadata.labels; Selectors dùng để lọc (kubectl get -l) hoặc kết nối (Service, ReplicaSet, NetworkPolicy).',
      'Annotations cũng ở metadata nhưng dùng ghi thông tin bổ sung (build version, email liên hệ), không dùng để lọc.'
    ],
    commands: ['kubectl get pods -l env=prod,tier=frontend', 'kubectl get all --show-labels'],
    examTip: 'Khi đề yêu cầu tìm số lượng tài nguyên theo nhiều điều kiện, dùng -l key1=val1,key2=val2 --no-headers | wc -l.'
  },
  '03.09': {
    overview: 'Taints (gắn trên Node) và Tolerations (gắn trên Pod) để chặn Pod không phù hợp vào Node.',
    points: [
      '3 hiệu ứng (effect): NoSchedule (chặn Pod mới), PreferNoSchedule (cố gắng tránh), NoExecute (chặn mới VÀ đuổi luôn Pod cũ không có toleration).',
      'Taint/Toleration chỉ CHẶN Pod không có quyền vào node đó, KHÔNG bắt buộc Pod có toleration phải chạy trên node đó (muốn ép vào phải kết hợp Node Affinity/nodeSelector).'
    ],
    commands: ['kubectl taint nodes node1 app=blue:NoSchedule', 'kubectl taint nodes node1 app=blue:NoSchedule-'],
    examTip: 'Gỡ taint bằng cách thêm dấu trừ (-) ngay cuối chuỗi taint. Master/control-plane mặc định có taint ngăn Pod thường chạy lên.'
  },
  '03.12': {
    overview: 'Node Selector là cách đơn giản nhất để yêu cầu Pod chạy trên Node mang nhãn cụ thể.',
    points: [
      'Bước 1: Gắn nhãn cho node (kubectl label nodes <node> size=Large). Bước 2: Khai báo spec.nodeSelector trong Pod.',
      'Hạn chế: chỉ hỗ trợ khớp chính xác 1 điều kiện AND, không có phép OR hay NOT (cần phức tạp hơn thì dùng Node Affinity).'
    ],
    commands: ['kubectl label nodes node01 disktype=ssd', 'kubectl get nodes --show-labels'],
    examTip: 'Nếu không có node nào mang nhãn khớp nodeSelector, Pod sẽ ở Pending mãi mãi.'
  },
  '03.13': {
    overview: 'Node Affinity cung cấp quy tắc chọn Node linh hoạt (In, NotIn, Exists...) với mức cứng và mềm.',
    points: [
      'requiredDuringSchedulingIgnoredDuringExecution: bắt buộc cứng — không khớp node nào thì Pod Pending.',
      'preferredDuringSchedulingIgnoredDuringExecution: ưu tiên mềm — không khớp vẫn lập lịch sang node khác.',
      'IgnoredDuringExecution nghĩa là nếu nhãn node thay đổi khi Pod đang chạy, Pod vẫn tiếp tục chạy không bị đuổi.'
    ],
    commands: ['kubectl explain pod.spec.affinity.nodeAffinity'],
    examTip: 'Dùng operator: Exists khi chỉ cần kiểm tra sự tồn tại của key nhãn (không ghi values).'
  },
  '03.17': {
    overview: 'Resource Requests & Limits kiểm soát mức CPU và bộ nhớ (Memory) cho container.',
    points: [
      'Requests: mức tài nguyên tối thiểu Scheduler dùng để chọn node đủ chỗ. Limits: mức trần tối đa khi chạy.',
      'Vượt CPU limit → container bị bóp tốc độ (throttled), KHÔNG bị giết. Vượt Memory limit → container bị giết (OOMKilled).',
      'LimitRange đặt mặc định cho từng Pod/container trong namespace; ResourceQuota giới hạn tổng cả namespace.'
    ],
    commands: ['kubectl describe node', 'kubectl top pods', 'kubectl top nodes'],
    examTip: 'Nhớ quy đổi: 1 CPU = 1000m (millicores); 1Gi = 1024Mi.'
  },
  '03.21': {
    overview: 'DaemonSet đảm bảo mỗi Node trong cụm đều chạy đúng 1 bản sao Pod.',
    points: [
      'Tự động tạo Pod khi thêm node mới và tự dọn khi gỡ node.',
      'Ứng dụng thực tế: kube-proxy, plugin mạng CNI (Calico/Weave/Kindnet), thu thập log (Fluentd), agent giám sát.'
    ],
    commands: ['kubectl get ds -A', 'kubectl create deploy ds-temp --image=nginx --dry-run=client -o yaml'],
    examTip: 'Không có lệnh kubectl create daemonset — mẹo thi CKA: sinh YAML từ create deployment --dry-run=client -o yaml, đổi kind: DaemonSet và xóa replicas + strategy!'
  },
  '03.24': {
    overview: 'Static Pods do kubelet trên node tự tạo và giám sát trực tiếp từ thư mục manifest, không cần API server.',
    points: [
      'Đường dẫn mặc định trên kubeadm là /etc/kubernetes/manifests (kiểm tra tham số staticPodPath trong /var/lib/kubelet/config.yaml).',
      'API server tạo ra Mirror Pod chỉ đọc (tên có hậu tố -<tên-node>) để bạn thấy bằng kubectl get pods, nhưng muốn sửa/xóa phải sửa tệp YAML trên node đó.'
    ],
    commands: ['ls /etc/kubernetes/manifests', 'grep staticPodPath /var/lib/kubelet/config.yaml'],
    examTip: 'Các thành phần Control Plane (apiserver, etcd, scheduler, controller-manager) trên kubeadm đều là Static Pod!'
  },
  '03.27': {
    overview: 'PriorityClass xác định độ ưu tiên lập lịch và quyền đẩy (preemption) Pod ưu tiên thấp hơn.',
    points: [
      'PriorityClass là tài nguyên cấp cụm (không thuộc namespace), giá trị value càng lớn càng ưu tiên.',
      'Gắn vào Pod qua trường spec.priorityClassName; nếu cụm hết tài nguyên, Pod ưu tiên cao có thể đẩy Pod ưu tiên thấp ra.'
    ],
    commands: ['kubectl get priorityclasses', 'kubectl create priorityclass high-priority --value=1000000 --description="high"'],
    examTip: 'Chỉ định preemptionPolicy: Never nếu muốn ưu tiên xếp hàng nhưng không đuổi Pod đang chạy.'
  },
  '03.29': {
    overview: 'Cấu hình và chạy nhiều Scheduler song song trong cùng cụm Kubernetes.',
    points: [
      'Có thể triển khai thêm custom scheduler và chọn cho Pod bằng trường spec.schedulerName.',
      'Mỗi scheduler cần có --scheduler-name riêng (hoặc profile trong KubeSchedulerConfiguration) và leader-election riêng nếu chạy nhiều bản.'
    ],
    commands: ['kubectl get events -o wide', 'kubectl get pods -n kube-system'],
    examTip: 'Kiểm tra Pod được scheduler nào lập lịch bằng kubectl get events.'
  },
  '03.34': {
    overview: 'Admission Controllers kiểm tra và chỉnh sửa yêu cầu gửi tới API server sau bước phân quyền.',
    points: [
      'Luồng xử lý API: Authentication → Authorization (RBAC) → Mutating Admission → Validating Admission → Lưu etcd.',
      'Mutating có thể tự sửa/bổ sung đối tượng (ví dụ tự gắn DefaultStorageClass), còn Validating chỉ cho phép hoặc từ chối (ví dụ NamespaceExists).'
    ],
    commands: ['kube-apiserver -h | grep enable-admission-plugins', 'grep admission /etc/kubernetes/manifests/kube-apiserver.yaml'],
    examTip: 'Mutating Admission luôn chạy TRƯỚC Validating Admission.'
  },
  '04.03': {
    overview: 'Giám sát mức dùng CPU/RAM của Node và Pod bằng Metrics Server.',
    points: [
      'Metrics Server thu thập chỉ số từ cAdvisor bên trong kubelet và lưu trên bộ nhớ (không lưu lịch sử dài hạn như Prometheus).',
      'Cho phép chạy lệnh kubectl top node và kubectl top pod.'
    ],
    commands: ['kubectl top nodes', 'kubectl top pods --sort-by=cpu', 'kubectl top pods -A --sort-by=memory'],
    examTip: 'Hay gặp trong CKA: tìm Pod ăn nhiều CPU nhất trong 1 namespace → kubectl top pod -n <ns> --sort-by=cpu.'
  },
  '04.06': {
    overview: 'Xem và xử lý log của container đang chạy hoặc vừa bị lỗi khởi động lại.',
    points: [
      'kubectl logs đọc stdout/stderr của container; thêm -f để theo dõi trực tiếp.',
      'Nếu Pod có nhiều container, bắt buộc chỉ định -c <tên-container>; nếu container bị crash restart, thêm --previous (-p) để xem log lần chạy trước khi chết.'
    ],
    commands: ['kubectl logs <pod>', 'kubectl logs <pod> -c <container>', 'kubectl logs <pod> --previous'],
    examTip: 'Khi Pod ở CrashLoopBackOff, lệnh đầu tiên nên chạy là kubectl logs <pod> --previous.'
  },
  '05.03': {
    overview: 'Chiến lược nâng cấp Rolling Update và hoàn tác Rollback cho Deployment.',
    points: [
      '2 chiến lược: Recreate (xóa hết Pod cũ rồi tạo mới — có downtime) và RollingUpdate (mặc định — thay từng Pod một không gián đoạn).',
      'Mọi thay đổi trong spec.template tạo ra revision mới; kubectl rollout undo đưa Deployment về bản trước.'
    ],
    commands: ['kubectl rollout status deploy/myapp', 'kubectl rollout history deploy/myapp', 'kubectl set image deploy/myapp nginx=nginx:1.25', 'kubectl rollout undo deploy/myapp'],
    examTip: 'Thêm --to-revision=<số> vào rollout undo để quay về đúng phiên bản mong muốn.'
  },
  '05.07': {
    overview: 'Phân biệt CMD và ENTRYPOINT trong Dockerfile để hiểu cách Kubernetes ghi đè lệnh khởi chạy.',
    points: [
      'ENTRYPOINT là chương trình chính luôn chạy; CMD là tham số mặc định truyền vào ENTRYPOINT (hoặc lệnh mặc định nếu không có ENTRYPOINT).',
      'Khi truyền tham số lúc docker run, nó ghi đè CMD chứ không ghi đè ENTRYPOINT.'
    ],
    examTip: 'Nắm chắc cặp này để không nhầm command và args trong YAML Kubernetes ở bài sau.'
  },
  '05.08': {
    overview: 'Ánh xạ command và args trong Pod YAML với ENTRYPOINT và CMD của Docker.',
    points: [
      'spec.containers[].command trong Kubernetes ghi đè ENTRYPOINT của Docker.',
      'spec.containers[].args trong Kubernetes ghi đè CMD của Docker.'
    ],
    commands: ['kubectl run sleeper --image=busybox -- sleep 3600'],
    examTip: 'Nhớ nhanh: command = ENTRYPOINT, args = CMD (rất hay bị nhầm tên trong lúc thi!).'
  },
  '05.11': {
    overview: '3 cách truyền biến môi trường (env) vào container trong Pod.',
    points: [
      '1) Giá trị trực tiếp (name + value). 2) Lấy từ ConfigMap (valueFrom.configMapKeyRef hoặc envFrom). 3) Lấy từ Secret (valueFrom.secretKeyRef hoặc envFrom).'
    ],
    commands: ['kubectl exec <pod> -- printenv'],
    examTip: 'env là danh sách từng biến lẻ, còn envFrom nạp toàn bộ key-value của cả ConfigMap/Secret.'
  },
  '05.12': {
    overview: 'ConfigMap tách cấu hình không nhạy cảm ra khỏi container image.',
    points: [
      'Tạo bằng --from-literal, --from-file hoặc YAML.',
      'Gắn vào Pod bằng 3 cách: biến môi trường lẻ (configMapKeyRef), toàn bộ biến môi trường (envFrom), hoặc mount thành tệp trong Volume.'
    ],
    commands: ['kubectl create cm app-config --from-literal=APP_COLOR=blue', 'kubectl get cm app-config -o yaml'],
    examTip: 'Biến môi trường từ ConfigMap KHÔNG tự cập nhật khi sửa ConfigMap (phải restart Pod), nhưng Volume mount thì tự cập nhật sau vài chục giây.'
  },
  '05.15': {
    overview: 'Secret lưu thông tin nhạy cảm (mật khẩu, token, chứng chỉ) mã hóa Base64.',
    points: [
      'Base64 KHÔNG phải là mã hóa bảo mật (ai có quyền đọc Secret đều giải mã được) — cần kết hợp RBAC và Encryption at Rest cho etcd.',
      'Gắn vào Pod tương tự ConfigMap: envFrom.secretRef, secretKeyRef hoặc volume mount.'
    ],
    commands: ['kubectl create secret generic db-secret --from-literal=DB_PASS=12345', 'echo -n "12345" | base64', 'echo "MTIzNDU=" | base64 -d'],
    examTip: 'Khi mã hóa bằng echo để dán vào YAML Secret, luôn dùng echo -n để tránh dính ký tự xuống dòng!'
  },
  '05.22': {
    overview: 'Multi-Container Pod chạy nhiều container cộng tác chặt chẽ trong cùng 1 Pod.',
    points: [
      'Các container trong cùng Pod cùng vòng đời, dùng chung mạng (localhost) và chia sẻ volume qua emptyDir.',
      '3 mẫu thiết kế phổ biến: Sidecar (gửi log/proxy), Adapter (chuẩn hóa định dạng), Ambassador (cầu nối kết nối).'
    ],
    commands: ['kubectl logs <pod> -c <container>', 'kubectl exec <pod> -c <container> -- ls'],
    examTip: 'Native Sidecar (từ K8s 1.28+) khai báo trong initContainers kèm restartPolicy: Always để chạy xuyên suốt vòng đời Pod.'
  },
  '05.30': {
    overview: 'Horizontal Pod Autoscaler (HPA) tự động tăng/giảm số lượng Pod theo tải CPU/RAM.',
    points: [
      'HPA yêu cầu cụm đã cài Metrics Server và Pod phải khai báo resources.requests.',
      'Khai báo minReplicas, maxReplicas và ngưỡng target (ví dụ CPU 50%).'
    ],
    commands: ['kubectl autoscale deployment php-apache --cpu-percent=50 --min=1 --max=10', 'kubectl get hpa'],
    examTip: 'HPA mới (autoscaling/v2) hỗ trợ thêm behavior (stabilizationWindowSeconds) để kiểm soát tốc độ scale-down.'
  },
  '06.03': {
    overview: 'Quy trình bảo trì/nâng cấp hệ điều hành cho Node không gây gián đoạn ứng dụng.',
    points: [
      'kubectl drain <node> --ignore-daemonsets: tự động cordon và đẩy các Pod ứng dụng sang node khác an toàn.',
      'kubectl cordon <node>: chỉ chặn Pod mới, không đuổi Pod cũ. Sau khi bảo trì xong, chạy kubectl uncordon <node>.'
    ],
    commands: ['kubectl drain node01 --ignore-daemonsets --delete-emptydir-data', 'kubectl cordon node01', 'kubectl uncordon node01'],
    examTip: 'Pod đơn lẻ (không thuộc Deployment/RS/DaemonSet) sẽ chặn drain trừ khi dùng --force (lưu ý: --force sẽ xóa vĩnh viễn Pod đơn đó!).'
  },
  '06.07': {
    overview: 'Chiến lược nâng cấp cụm Kubernetes bằng kubeadm từng bước một (minor version).',
    points: [
      'Quy tắc lệch phiên bản: chỉ nâng cấp từng phiên bản phụ một lần (ví dụ 1.31 → 1.32 → 1.33), không nhảy cóc.',
      'Thứ tự bắt buộc: nâng cấp Control Plane trước (kubeadm → upgrade plan/apply → kubelet & kubectl), sau đó drain & nâng cấp từng Worker Node (kubeadm → upgrade node → kubelet & kubectl → uncordon).'
    ],
    commands: ['kubeadm upgrade plan', 'kubeadm upgrade apply v1.xx.x', 'kubeadm upgrade node', 'systemctl daemon-reload && systemctl restart kubelet'],
    examTip: 'Câu nâng cấp cụm gần như CHẮC CHẮN có trong đề thi CKA — nhớ làm đủ 4 bước trên mỗi node: nâng kubeadm → upgrade apply/node → nâng kubelet/kubectl → daemon-reload & restart kubelet!'
  },
  '06.10': {
    overview: 'Sao lưu (Backup) và Khôi phục (Restore) cơ sở dữ liệu etcd bằng etcdctl.',
    points: [
      'Backup: dùng etcdctl snapshot save kèm --endpoints, --cacert, --cert, --key.',
      'Restore: dùng etcdctl snapshot restore <file> --data-dir=<thư-mục-mới>, sau đó sửa hostPath trong /etc/kubernetes/manifests/etcd.yaml trỏ sang thư mục mới đó.'
    ],
    commands: ['ETCDCTL_API=3 etcdctl snapshot save /tmp/backup.db --endpoints=https://127.0.0.1:2379 --cacert=... --cert=... --key=...', 'ETCDCTL_API=3 etcdctl snapshot restore /tmp/backup.db --data-dir=/var/lib/etcd-backup'],
    examTip: 'Câu Backup & Restore etcd là câu "ăn điểm chắc" trong CKA! Đừng quên kiểm tra lại thư mục --data-dir và sửa cả volume hostPath trong etcd.yaml.'
  },
  '07.07': {
    overview: 'Hệ thống chứng chỉ TLS trong Kubernetes: ai cần chứng chỉ server và ai cần chứng chỉ client.',
    points: [
      'Mọi thành phần đều tin tưởng chung một Certificate Authority (CA) của cụm (/etc/kubernetes/pki/ca.crt).',
      'Server certs: kube-apiserver, etcd, kubelet. Client certs: admin, scheduler, controller-manager, kube-proxy, apiserver-to-etcd, apiserver-to-kubelet.'
    ],
    commands: ['ls /etc/kubernetes/pki', 'openssl x509 -in /etc/kubernetes/pki/apiserver.crt -text -noout'],
    examTip: 'Nhanh nhất để kiểm tra hạn chứng chỉ toàn cụm kubeadm: kubeadm certs check-expiration.'
  },
  '07.13': {
    overview: 'Cấp chứng chỉ mới cho user qua Certificates API (CertificateSigningRequest - CSR).',
    points: [
      'Quy trình 4 bước: tạo khóa & tệp .csr → mã hóa base64 đưa vào đối tượng YAML CertificateSigningRequest → admin duyệt bằng kubectl certificate approve → lấy chứng chỉ đã ký từ .status.certificate và giải mã base64.'
    ],
    commands: ['kubectl get csr', 'kubectl certificate approve jane', 'kubectl get csr jane -o jsonpath="{.status.certificate}" | base64 -d > jane.crt'],
    examTip: 'Nhớ encode tệp .csr bằng base64 -w 0 (không xuống dòng) trước khi dán vào trường spec.request.'
  },
  '07.16': {
    overview: 'KubeConfig quản lý thông tin đăng nhập nhiều cụm, tài khoản và context.',
    points: [
      'Gồm 3 phần: clusters (địa chỉ server + CA), users (chứng chỉ/token đăng nhập) và contexts (ghép 1 cluster + 1 user + tùy chọn namespace).',
      'Mặc định đọc tại ~/.kube/config (có thể ghi đè bằng cờ --kubeconfig hoặc biến môi trường KUBECONFIG).'
    ],
    commands: ['kubectl config view', 'kubectl config current-context', 'kubectl config use-context <ctx>'],
    examTip: 'Cờ --kubeconfig=<file> giúp gọi nhanh cụm khác mà không cần đổi tệp mặc định.'
  },
  '07.22': {
    overview: 'RBAC (Role & RoleBinding) phân quyền chi tiết trong phạm vi một Namespace.',
    points: [
      'Role định nghĩa các quy tắc (apiGroups, resources, verbs). Core API group (pods, services, configmaps...) dùng apiGroups: [""].',
      'RoleBinding nối Role đó với User, Group hoặc ServiceAccount trong cùng namespace.'
    ],
    commands: ['kubectl create role dev --verb=get,list,create --resource=pods', 'kubectl create rolebinding dev-bind --role=dev --user=john', 'kubectl auth can-i create pods --as=john'],
    examTip: 'Luôn kiểm tra lại quyền vừa cấp bằng kubectl auth can-i <verb> <resource> --as=<user> -n <ns>!'
  },
  '07.25': {
    overview: 'ClusterRole và ClusterRoleBinding cấp quyền ở phạm vi toàn cụm (Cluster-scoped).',
    points: [
      'Dùng cho các tài nguyên không thuộc namespace (nodes, persistentvolumes, namespaces, clusterroles...) HOẶC muốn cấp quyền đọc tài nguyên trên TẤT CẢ các namespace.',
      'Mẹo: có thể dùng ClusterRole kết hợp với RoleBinding để tái sử dụng bộ quyền nhưng chỉ giới hạn trong 1 namespace cụ thể.'
    ],
    commands: ['kubectl api-resources --namespaced=false', 'kubectl create clusterrole node-admin --verb=get,list --resource=nodes', 'kubectl create clusterrolebinding node-bind --clusterrole=node-admin --user=michelle'],
    examTip: 'Dùng kubectl api-resources --namespaced=false để xem nhanh tài nguyên nào là cấp cụm.'
  },
  '07.28': {
    overview: 'ServiceAccount là danh tính để ứng dụng/Pod gọi Kubernetes API.',
    points: [
      'Mỗi namespace tự có sẵn ServiceAccount tên default; gắn ServiceAccount riêng vào Pod qua spec.serviceAccountName.',
      'Từ K8s 1.24+, tạo ServiceAccount không tự sinh Secret token vĩnh viễn nữa — dùng TokenRequest API (kubectl create token) với token có thời hạn.'
    ],
    commands: ['kubectl create sa dashboard-sa', 'kubectl create token dashboard-sa'],
    examTip: 'Khi tạo RoleBinding cho ServiceAccount, dùng cờ --serviceaccount=<namespace>:<tên-sa>.'
  },
  '07.31': {
    overview: 'Kéo container image từ Private Registry bằng imagePullSecrets.',
    points: [
      'Bước 1: Tạo Secret kiểu docker-registry chứa thông tin đăng nhập registry.',
      'Bước 2: Khai báo spec.imagePullSecrets: [{name: <tên-secret>}] trong Pod YAML.'
    ],
    commands: ['kubectl create secret docker-registry regcred --docker-server=... --docker-username=... --docker-password=...'],
    examTip: 'Nếu Pod báo ErrImagePull với private registry, kiểm tra lại imagePullSecrets và đúng namespace của Secret.'
  },
  '07.35': {
    overview: 'SecurityContext thiết lập quyền người dùng (UID/GID) và Linux Capabilities cho Pod/Container.',
    points: [
      'Có thể đặt ở cấp Pod (áp cho mọi container) hoặc cấp Container (ghi đè cấp Pod).',
      'Lưu ý quan trọng: capabilities (add/drop) CHỈ đặt được ở cấp Container, không đặt ở cấp Pod.'
    ],
    commands: ['kubectl exec <pod> -- id'],
    examTip: 'Nhớ vị trí: runAsUser có ở cả Pod và Container, còn capabilities chỉ có trong container.securityContext!'
  },
  '07.38': {
    overview: 'NetworkPolicy là tường lửa cấp Pod kiểm soát lưu lượng mạng đi vào (Ingress) và đi ra (Egress).',
    points: [
      'Mặc định mọi Pod trong cụm đều kết nối tự do với nhau. Khi có ít nhất 1 NetworkPolicy chọn trúng Pod (podSelector) và bật policyTypes (Ingress/Egress), mọi lưu lượng KHÔNG khớp luật sẽ bị chặn.',
      'Chú ý phân biệt dấu gạch ngang (-): 2 điều kiện trong CÙNG 1 phần tử danh sách là AND (và), tách thành 2 dấu gạch ngang là OR (hoặc)!'
    ],
    commands: ['kubectl get netpol -A', 'kubectl describe netpol <name>'],
    examTip: 'Lỗi kinh điển khi thi CKA: gõ thừa dấu gạch ngang (-) trước podSelector bên cạnh namespaceSelector biến AND thành OR!'
  },
  '07.43': {
    overview: 'CRD (Custom Resource Definition), Custom Controller và Operator mở rộng Kubernetes.',
    points: [
      'CRD cho phép định nghĩa thêm kiểu tài nguyên mới (kind tùy chỉnh) để API server lưu vào etcd.',
      'Custom Controller theo dõi tài nguyên mới đó để hành động; Operator = CRD + Custom Controller đóng gói tri thức vận hành ứng dụng phức tạp.'
    ],
    commands: ['kubectl get crd'],
    examTip: 'CRD chỉ khai báo "cấu trúc dữ liệu"; cần Controller đi kèm mới có hành động thực thi.'
  },
  '08.06': {
    overview: 'Volumes giúp dữ liệu tồn tại khi container khởi động lại hoặc chia sẻ giữa các container trong Pod.',
    points: [
      'emptyDir: tạo thư mục trống theo vòng đời Pod (mất khi Pod bị xóa).',
      'hostPath: gắn trực tiếp thư mục trên máy Node (chỉ dùng cho 1 node / mục đích hệ thống, không phù hợp cụm nhiều node).'
    ],
    examTip: 'Trong Pod YAML: spec.volumes khai báo nguồn ổ đĩa, spec.containers[].volumeMounts khai báo đường dẫn gắn vào container.'
  },
  '08.07': {
    overview: 'PersistentVolume (PV) là tài nguyên lưu trữ cấp cụm do quản trị viên chuẩn bị sẵn.',
    points: [
      'PV không thuộc namespace; có dung lượng (capacity), accessModes (ReadWriteOnce, ReadOnlyMany, ReadWriteMany) và reclaimPolicy (Retain, Delete, Recycle).',
      'Retain giữ lại dữ liệu khi xóa PVC nhưng PV ở trạng thái Released và cần admin dọn thủ công mới dùng lại được.'
    ],
    commands: ['kubectl get pv'],
    examTip: 'Nhớ 3 chế độ AccessMode viết tắt: RWO (1 node đọc/ghi), ROX (nhiều node chỉ đọc), RWX (nhiều node đọc/ghi).'
  },
  '08.08': {
    overview: 'PersistentVolumeClaim (PVC) là phiếu yêu cầu dung lượng lưu trữ của người dùng trong 1 namespace.',
    points: [
      'PVC tự động ghép cặp 1–1 (Bound) với PV thỏa mãn dung lượng, accessModes, storageClassName và selector.',
      'Pod gắn lưu trữ bằng cách trỏ persistentVolumeClaim.claimName tới tên PVC (không trỏ trực tiếp PV).'
    ],
    commands: ['kubectl get pvc', 'kubectl describe pvc <name>'],
    examTip: 'PVC đứng mãi ở Pending? Kiểm tra dung lượng yêu cầu, accessModes, storageClassName (phải khớp PV) hoặc VolumeBindingMode: WaitForFirstConsumer.'
  },
  '08.14': {
    overview: 'StorageClass cho phép cấp phát tự động (Dynamic Provisioning) PV ngay khi có PVC.',
    points: [
      'Thay vì admin phải tạo sẵn từng PV thủ công, StorageClass gọi provisioner (AWS EBS, GCE PD, local-path...) tự tạo ổ đĩa và PV tương ứng.',
      'volumeBindingMode: WaitForFirstConsumer hoãn cấp ổ cho tới khi có Pod sử dụng để đảm bảo ổ đĩa nằm cùng vùng (zone/node) với Pod.'
    ],
    commands: ['kubectl get sc', 'kubectl describe sc <name>'],
    examTip: 'Để đặt StorageClass mặc định, gắn annotation storageclass.kubernetes.io/is-default-class: "true".'
  },
  '09.10': {
    overview: 'Các cổng mạng bắt buộc phải mở trong một cụm Kubernetes.',
    points: [
      'Control Plane: 6443 (kube-apiserver), 2379–2380 (etcd), 10250 (kubelet), 10259 (kube-scheduler), 10257 (kube-controller-manager).',
      'Worker Node: 10250 (kubelet) và 30000–32767 (NodePort Services).'
    ],
    commands: ['ss -tulpn', 'netstat -plnt'],
    examTip: 'Nhớ 3 cổng hay gặp nhất khi troubleshoot: 6443 (API), 2379 (etcd), 10250 (kubelet).'
  },
  '09.15': {
    overview: 'CNI (Container Network Interface) thiết lập mạng giúp mọi Pod có IP riêng và giao tiếp trực tiếp không qua NAT.',
    points: [
      'Kubelet đọc tệp cấu hình CNI tại /etc/cni/net.d/ và gọi plugin thực thi tại /opt/cni/bin/.',
      'Các CNI phổ biến: Calico, Cilium, Flannel, Weave Net, Kindnet.'
    ],
    commands: ['ls /etc/cni/net.d/', 'ls /opt/cni/bin/'],
    examTip: 'Nếu mọi node đều NotReady và CoreDNS ở Pending sau khi kubeadm init → nguyên nhân hầu như luôn là chưa cài hoặc cài lỗi plugin CNI!'
  },
  '09.26': {
    overview: 'CoreDNS cung cấp dịch vụ phân giải tên miền nội bộ cho mọi Service và Pod trong cụm.',
    points: [
      'CoreDNS chạy dạng Deployment trong kube-system, cấu hình nằm ở ConfigMap tên coredns (tệp Corefile).',
      'Định dạng tên đầy đủ (FQDN) của Service: <service>.<namespace>.svc.cluster.local; mỗi Pod tự nhận IP của kube-dns trong /etc/resolv.conf.'
    ],
    commands: ['kubectl get cm coredns -n kube-system -o yaml', 'kubectl exec <pod> -- cat /etc/resolv.conf', 'kubectl exec <pod> -- nslookup kubernetes.default'],
    examTip: 'DNS trong cụm lỗi? Kiểm tra Pod coredns trong kube-system và Service kube-dns + endpoints của nó.'
  },
  '09.29': {
    overview: 'Ingress định tuyến lưu lượng HTTP/HTTPS từ bên ngoài vào các Service theo tên miền (host) và đường dẫn (path).',
    points: [
      'Cần 2 thành phần: Ingress Controller (như NGINX Ingress, Traefik — bộ proxy thực thi) và Ingress Resource (tệp YAML khai báo luật).',
      'Hỗ trợ định tuyến theo path (/wear, /watch), theo host (wear.my-store.com) và chấm dứt SSL/TLS tập trung.'
    ],
    commands: ['kubectl create ingress my-ing --class=nginx --rule="host/path*=svc:80"', 'kubectl get ingress -A', 'kubectl describe ingress <name>'],
    examTip: 'Chú ý trường ingressClassName và annotation rewrite-target (nếu ứng dụng backend phục vụ ở / thay vì /prefix).'
  },
  '09.36': {
    overview: 'Gateway API là thế hệ kế nhiệm hiện đại của Ingress (cập nhật trọng tâm CKA 2025).',
    points: [
      'Tách biệt vai trò rõ ràng qua 3 tài nguyên: GatewayClass (hạ tầng), Gateway (điểm nhận lưu lượng/cổng/TLS) và HTTPRoute (luật định tuyến đường dẫn, header, chia % traffic).',
      'Hỗ trợ mạnh hơn Ingress: định tuyến đa giao thức (HTTP, TCP, TLS, gRPC), chia lưu lượng canary chuẩn không cần annotation riêng của từng hãng.'
    ],
    commands: ['kubectl get gatewayclass,gateway,httproute -A'],
    examTip: 'CKA mới có câu chuyển từ Ingress sang Gateway + HTTPRoute — nhớ gắn parentRefs trong HTTPRoute trỏ đúng tên Gateway!'
  },
  '10.03': {
    overview: 'Thiết kế Control Plane sẵn sàng cao (High Availability - HA) và kiến trúc etcd HA.',
    points: [
      'Control Plane HA chạy nhiều bản API Server sau Load Balancer; Scheduler và Controller Manager dùng cơ chế Leader Election (chỉ 1 bản active).',
      'etcd HA dùng thuật toán Raft cần đa số phiếu (Quorum = N/2 + 1) → luôn chọn số node lẻ (3, 5, 7); cụm 3 node chịu hỏng 1, cụm 5 node chịu hỏng 2.'
    ],
    examTip: 'Số node etcd tối thiểu để có HA là 3 (cụm 2 node không chịu được mất máy nào vì mất quorum).'
  },
  '11.04': {
    overview: 'Quy trình chuẩn dựng cụm Kubernetes bằng kubeadm từ đầu.',
    points: [
      'Bước 1: Chuẩn bị hệ điều hành (tắt swap, bật ip_forward, cài containerd với SystemdCgroup=true).',
      'Bước 2: Cài kubeadm, kubelet, kubectl trên tất cả các node.',
      'Bước 3: Chạy kubeadm init trên Control Plane → cấu hình ~/.kube/config → cài mạng CNI.',
      'Bước 4: Chạy kubeadm join trên các Worker Node.'
    ],
    commands: ['kubeadm init --pod-network-cidr=10.244.0.0/16', 'kubeadm token create --print-join-command'],
    examTip: 'Nhớ kiểm tra dải --pod-network-cidr khớp với cấu hình của plugin CNI bạn sắp cài.'
  },
  '12.07': {
    overview: 'Helm quản lý gói ứng dụng Kubernetes qua Chart (mẫu) và Release (bản cài đặt).',
    points: [
      'Helm v3 bỏ Tiller, lưu lịch sử release trực tiếp bằng Secret trong namespace của Kubernetes.',
      'Các thao tác cốt lõi: thêm repo, tìm chart, cài đặt, nâng cấp (upgrade), xem danh sách (list), hoàn tác (rollback) và gỡ bỏ (uninstall).'
    ],
    commands: ['helm repo add bitnami https://charts.bitnami.com/bitnami', 'helm repo update', 'helm install <release> <chart>', 'helm upgrade --install <release> <chart> --set key=val', 'helm list -A', 'helm rollback <release> 1'],
    examTip: 'Dùng helm template để xem trước YAML mà không cài; dùng --values (-f) hoặc --set để ghi đè tham số.'
  },
  '13.04': {
    overview: 'Kustomize tùy biến cấu hình YAML thuần không cần template, tích hợp sẵn trong kubectl.',
    points: [
      'Tệp kustomization.yaml liệt kê resources và các biến đổi (namePrefix, commonLabels, images, configMapGenerator, patches).',
      'Mô hình Base + Overlays (dev/staging/prod) giúp tái sử dụng cấu hình chung mà vẫn tách biệt riêng từng môi trường.'
    ],
    commands: ['kubectl kustomize ./overlay/dev', 'kubectl apply -k ./overlay/dev'],
    examTip: 'Phân biệt cờ: -f cho tệp YAML thường, -k cho thư mục Kustomize!'
  },
  '14.02': {
    overview: 'Quy trình xử lý sự cố ứng dụng (Application Failure) từ ngoài vào trong.',
    points: [
      '1) Kiểm tra kết nối web/Service → 2) Kiểm tra Service selector & Endpoints → 3) Kiểm tra trạng thái Pod (Pending, CrashLoopBackOff, ImagePullBackOff) → 4) Đọc kubectl describe pod (Events) và kubectl logs (--previous) → 5) Kiểm tra ConfigMap/Secret/DB.'
    ],
    commands: ['kubectl get pods,svc,ep', 'kubectl describe pod <name>', 'kubectl logs <name> --previous'],
    examTip: 'Đừng đoán mò — 90% nguyên nhân lỗi Pod nằm ngay ở dòng cuối của kubectl describe pod hoặc kubectl logs.'
  },
  '14.05': {
    overview: 'Quy trình xử lý sự cố Control Plane (API Server, Scheduler, Controller Manager, etcd).',
    points: [
      'Kiểm tra Pod hệ thống trong kube-system; nếu kubectl không chạy được (lỗi cổng 6443), kiểm tra Static Pod manifest trong /etc/kubernetes/manifests/.',
      'Kiểm tra container bị thoát bằng crictl ps -a và đọc log bằng crictl logs <container-id>, hoặc kiểm tra kubelet bằng journalctl -u kubelet.'
    ],
    commands: ['ls -la /etc/kubernetes/manifests/', 'crictl ps -a', 'crictl logs <id>', 'journalctl -u kubelet -n 50'],
    examTip: 'Lỗi hay gặp trong đề thi: gõ sai tên lệnh, sai đường dẫn chứng chỉ TLS hoặc sai cổng etcd trong /etc/kubernetes/manifests/*.yaml.'
  },
  '14.08': {
    overview: 'Quy trình xử lý sự cố Worker Node ở trạng thái NotReady.',
    points: [
      '1) Kiểm tra node từ control plane (kubectl describe node → Conditions: MemoryPressure, DiskPressure, Ready).',
      '2) SSH vào worker: kiểm tra CPU/RAM/ổ đĩa (top, df -h), trạng thái dịch vụ kubelet & containerd (systemctl status), log kubelet (journalctl -u kubelet) và chứng chỉ/kubeconfig (/etc/kubernetes/kubelet.conf).'
    ],
    commands: ['kubectl describe node <node>', 'systemctl status kubelet containerd', 'journalctl -u kubelet -n 50 --no-pager', 'systemctl restart kubelet'],
    examTip: 'Hay gặp: kubelet bị stop, sai đường dẫn ca.crt trong kubelet.conf, hoặc sai cổng 6443 của API server.'
  },
  '15.03': {
    overview: 'Dùng JSONPath trích xuất chính xác trường dữ liệu từ kết quả kubectl.',
    points: [
      'Luôn xem cấu trúc gốc bằng -o json (hoặc jq) trước khi viết JSONPath.',
      'Dùng range để lặp mảng: {range .items[*]}{.metadata.name}{"\\t"}{.status.podIP}{"\\n"}{end}.',
      'Hỗ trợ sắp xếp trực tiếp bằng --sort-by=.metadata.name hoặc --sort-by=.spec.capacity.storage.'
    ],
    commands: ['kubectl get nodes -o jsonpath=\'{range .items[*]}{.metadata.name}{"\\n"}{end}\'', 'kubectl get pv --sort-by=.spec.capacity.storage'],
    examTip: 'Mẹo nhanh: kết hợp --sort-by với -o custom-columns=NAME:.metadata.name,CAPACITY:.spec.capacity.storage thường dễ viết hơn JSONPath!'
  }
}

function readSrtCues(file) {
  if (!file || !fs.existsSync(file)) return []
  const raw = fs.readFileSync(file, 'utf8').replace(/^\uFEFF/, '').replace(/\r/g, '')
  return raw
    .split(/\n\s*\n/)
    .filter(b => b.includes('-->'))
    .map(b => b.slice(b.indexOf('-->')).split('\n').slice(1).join(' ').replace(/<[^>]*>/g, '').replace(/\s+/g, ' ').trim())
    .filter(Boolean)
}

function extractCommands(text) {
  const found = new Set()
  const stopWords = new Set(['command','commands','and','or','we','you','they','it','is','are','was','were','to','in','on','of','for','the','a','an','that','this','with','from','will','can','so','then','now','here','there','see','which','where','when','if','as','by','at','but','not','have','has','let','lets','gives','shows','returns','outputs','lists','gets','runs','creates'])
  const patterns = [
    /\b(?:kubectl|kubeadm|crictl|etcdctl|helm|docker|nerdctl|ctr|systemctl|journalctl|openssl)\s+[a-z0-9_.:/\-=]+(?:\s+[a-z0-9_.:/\-=]+){0,3}/gi,
    /\/etc\/kubernetes\/[a-z0-9_./-]+/gi,
    /\/var\/lib\/[a-z0-9_./-]+/gi,
    /\/opt\/cni\/[a-z0-9_./-]+/gi,
    /\/etc\/cni\/[a-z0-9_./-]+/gi
  ]
  for (const re of patterns) {
    for (const m of text.matchAll(re)) {
      const tokens = m[0].trim().replace(/[.,;:!?]+$/, '').split(/\s+/)
      const clean = [tokens[0].toLowerCase()]
      for (let i = 1; i < tokens.length; i++) {
        const w = tokens[i].replace(/[.,;:!?"]+$/, '')
        if (!w || stopWords.has(w.toLowerCase())) break
        clean.push(w)
      }
      if (clean.length < 2 && !tokens[0].startsWith('/')) continue
      const s = clean.join(' ')
      if (s.length >= 8 && s.length <= 64) found.add(s)
      if (found.size >= 6) break
    }
    if (found.size >= 6) break
  }
  return [...found]
}

const SIGNAL_RE = /(quan trọng|lưu ý|nhớ rằng|cần phải|tuy nhiên|tóm lại|nói cách khác|mặc định|có nghĩa là|cho phép|bắt buộc|chính là|không thể|khác với|cách để|bước đầu tiên|ví dụ|thay vào đó|đảm bảo|cấu hình|kiểm tra|cổng|lệnh)/i
const NOISE_RE = /^(xin chào|chào mừng|trong bài giảng này|trong video này|cảm ơn|hẹn gặp lại|chúng ta sẽ|hãy bắt đầu|vậy là|được rồi|ok\b|ừm|à\b|và đó là)/i

function extractKeySentences(viCues) {
  if (!viCues.length) return []
  const joined = viCues.join(' ')
  const rawSentences = joined.split(/(?<=[.!?])\s+/).map(s => s.trim()).filter(s => s.length >= 38 && s.length <= 210)
  const scored = rawSentences.map((s, idx) => {
    if (NOISE_RE.test(s)) return { s, score: -5, idx }
    let score = 0
    if (SIGNAL_RE.test(s)) score += 3
    if (/\b(pod|node|cluster|service|deployment|replicaset|daemonset|etcd|kubelet|kubeadm|kubectl|crictl|containerd|docker|yaml|namespace|ingress|gateway|networkpolicy|rbac|role|secret|configmap|pvc|pv|storageclass|helm|kustomize|coredns|cni|taint|toleration|affinity|probe|hpa|vpa|crd|operator|tls|csr|jsonpath)\b/i.test(s)) score += 3
    if (/\d/.test(s)) score += 1
    if (idx > rawSentences.length * 0.7) score += 1
    return { s, score, idx }
  })
  scored.sort((a, b) => b.score - a.score || a.idx - b.idx)
  const picked = []
  for (const item of scored) {
    if (item.score <= 0 && picked.length >= 3) break
    const norm = item.s.toLowerCase().slice(0, 35)
    if (picked.some(p => p.s.toLowerCase().slice(0, 35) === norm)) continue
    picked.push(item)
    if (picked.length >= 5) break
  }
  picked.sort((a, b) => a.idx - b.idx)
  return picked.map(x => x.s)
}

export function buildSummary(item, viFile, enFile) {
  const id = item.id
  const curated = CURATED[id]
  const viCues = readSrtCues(viFile)
  const enCues = readSrtCues(enFile)
  const srtCommands = extractCommands(enCues.join(' ') + ' ' + viCues.join(' '))

  if (curated) {
    const cmds = curated.commands?.length ? curated.commands : srtCommands.slice(0, 4)
    return {
      id,
      title: item.title,
      chapter: item.chapter,
      overview: curated.overview,
      points: curated.points,
      commands: cmds,
      examTip: curated.examTip || ''
    }
  }

  const isSolution = /solution|demo|lab/i.test(item.title)
  const points = extractKeySentences(viCues)
  const overview = isSolution
    ? `Chữa bài thực hành / minh họa trực tiếp cho chủ đề "${item.title}" trong chương ${item.chapter}.`
    : `Các điểm trọng tâm trích từ bài giảng "${item.title}" (${item.chapter}).`

  return {
    id,
    title: item.title,
    chapter: item.chapter,
    overview,
    points: points.length ? points : [`Xem lại các thao tác chính và đối chiếu tài liệu Kubernetes cho chủ đề ${item.title}.`],
    commands: srtCommands.slice(0, 5),
    examTip: isSolution
      ? 'Hãy tự gõ lại toàn bộ lệnh vừa xem trong terminal KubeLab / 100 Lab để ghi nhớ thực chiến.'
      : 'Ghi chú thêm các lệnh hoặc mốc thời gian quan trọng vào cột Ghi chú bên phải để ôn nhanh trước ngày thi.'
  }
}
