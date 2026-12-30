const notes=[
['kubectl và cụm là hai thứ khác nhau','Hãy hình dung bạn đang ở bàn điều khiển. kubectl là chương trình gõ lệnh, còn cụm chứa những máy thực thi yêu cầu. get nghĩa là đọc, nodes là danh sách máy, -o wide yêu cầu thêm cột. Dấu $ cuối dòng báo Bash đang chờ bạn nhập. Không cần gõ dấu $.','Thử bỏ -o wide rồi so sánh các cột còn lại.'],
['Theo vết một yêu cầu','kubectl auth can-i hỏi hệ thống phân quyền trước khi thực hiện thao tác. Lệnh này không tạo Pod và không xóa node. Pod thuộc namespace, node thuộc toàn cụm. Vì vậy bạn có thể được phép thao tác với Pod nhưng không được quản lý máy chủ.','Đổi create pods thành list pods. Thử thêm -n kube-system và giải thích sự khác biệt.'],
['Ba phạm vi địa chỉ','Windows, terminal và Pod là các môi trường riêng. Cùng một địa chỉ 127.0.0.1 có thể trỏ tới ba nơi khác nhau. Trong kubectl exec hello -- wget ..., phần trước -- chọn Pod còn phần sau -- là chương trình chạy bên trong Pod.','Chạy kubectl get pod hello -o yaml và tìm các phần spec và status.'],
['Cấu trúc YAML','Dấu hai chấm nối khóa với giá trị. Các dòng thụt vào cùng mức là những thuộc tính ngang hàng. Dấu gạch đầu dòng mở một phần tử của danh sách. Dùng khoảng trắng thay vì tab. Trong lệnh cat, > ghi đè tệp và EOF riêng một dòng đánh dấu điểm kết thúc.','Đổi một nhãn trong tệp rồi chạy kubectl diff -f blue.yaml trước khi apply.'],
['Trạng thái mong muốn','Deployment → ReplicaSet → Pod. replicas là số bản sao bạn yêu cầu. Controller liên tục so sánh con số đó với số Pod đang có. Khi một bản bị xóa, nó tạo Pod mới nên tên và địa chỉ IP có thể thay đổi.','Tăng lên 3 Pod, quan sát, sau đó đưa về 2 trước khi chấm.'],
['Vẽ đường đi của một yêu cầu','client → store:8080 → Pod IP:80 → Nginx. Service dùng selector để tìm nhãn trên Pod. EndpointSlice cho biết những địa chỉ thực tế mà Service có thể gửi đến. Cổng 8080 ở đây không tự mở trên Windows.','Dùng kubectl get svc store -o yaml và tìm selector, port, targetPort.'],
['Đọc đơn vị tài nguyên','1000m CPU tương đương một CPU. Yêu cầu 50m là 5% của một CPU. Node selector so sánh chính xác cặp khóa và giá trị, không so khớp gần đúng.','Dùng kubectl get node --show-labels để tìm thêm một nhãn có thể chọn.'],
['Tách hai loại dữ kiện','kubectl logs đọc stdout và stderr của chương trình. describe tổng hợp trạng thái đối tượng và Events do hạ tầng ghi nhận. Một Pod chạy việc hữu hạn có thể ở trạng thái Succeeded, hiển thị là Completed.','So sánh kubectl logs logger và kubectl logs hello.'],
['Cài đặt thay đổi theo môi trường','Image giống nhau vẫn có thể chạy khác nhau nhờ biến môi trường. envFrom đưa toàn bộ cặp khóa và giá trị từ ConfigMap vào môi trường của tiến trình lúc khởi động.','Dùng kubectl get cm settings -o yaml rồi so với kubectl exec config-demo -- printenv MODE.'],
['Phân biệt rollout với scale','Scale chỉ thay đổi số bản đang chạy. Rollout tạo một mẫu Pod mới. undo khôi phục cấu hình cũ bằng một lần triển khai tiếp theo. Nó không khôi phục cơ sở dữ liệu.','Xem kubectl get rs -l app=release sau rollback.'],
['Sao lưu đúng đối tượng','Tệp YAML khai báo cấu hình, snapshot kho trạng thái lưu dữ liệu Kubernetes, còn dữ liệu ứng dụng nằm trong volume cần phương án riêng. Trong bài này ta chỉ thử lớp cấu hình.','Đọc cat backup.yaml và tìm dữ liệu bạn đã khôi phục.'],
['Ai được làm gì và ở đâu?','ServiceAccount là ai, Role cho phép làm gì, RoleBinding nối hai phần đó trong một không gian tên. get đọc một đối tượng, list đọc danh sách, watch theo dõi thay đổi.','Dùng kubectl describe role read-pods để tìm những quyền còn thiếu nếu muốn sửa Pod.'],
['Không nhầm selector với nguồn gửi','podSelector ở cấp spec chỉ Pod được bảo vệ. Trong mỗi quy tắc ingress, from mới là phía được quyền gửi đến. Muốn chặn thật cần plugin mạng hỗ trợ NetworkPolicy.','Giải thích khác nhau giữa ingress: [] và ingress: [{}]. Mảng rỗng không có quy tắc cho phép, còn một quy tắc rỗng cho phép mọi nguồn.'],
['PVC, PV và StorageClass','PVC là yêu cầu, PV là tài nguyên lưu trữ đáp ứng yêu cầu, StorageClass hướng dẫn cách cấp phát. volumeMounts nối tên volume với đường dẫn mà chương trình đọc ghi.','Xem kubectl describe pvc cache-data để tìm volume đã cấp.'],
['Tra cứu theo namespace','Tên đầy đủ thường có dạng service.namespace.svc.cluster.local. CoreDNS trả về địa chỉ Service. Nếu DNS đúng nhưng HTTP lỗi, kiểm tra endpoint, cổng và ứng dụng.','Từ Pod client chạy cat /etc/resolv.conf để tìm các miền được tự động nối thêm.'],
['Luồng vào ứng dụng','Máy khách → Ingress controller → Service → Pod. Quy tắc host và path chỉ định nơi gửi yêu cầu. Tạo một Ingress không tự tạo bản ghi DNS hay cài controller.','Tìm pathType và backend trong kubectl get ingress store-edge -o yaml.'],
['Vai trò của kubeadm','kubeadm khởi tạo cấu hình điều phối và kết nối các máy đã được chuẩn bị. Nó không tạo máy ảo. Kubelet là dịch vụ trên mỗi máy, còn kubectl chỉ cần có ở nơi quản trị.','Giải thích tại sao chỉ nhìn thấy một node ở lab, mặc dù plan.txt mô tả hai máy.'],
['Chart và release','Chart là gói template dùng lại được. Release là một bản cài cụ thể của gói này. helm template chỉ xem trước, còn helm upgrade --install gửi tài nguyên tới cụm.','Chạy helm get values sample để xem giá trị ghi đè.'],
['Kustomize hoạt động ở đâu?','kubectl kustomize dựng YAML ở phía máy khách. kubectl apply -k dựng và gửi kết quả vào API. Vì thế có thể xem trước mà chưa thay đổi cụm.','Xem kubectl diff -k overlay. Không có thay đổi thì không có kết quả khác biệt.'],
['Chẩn đoán từ ngoài vào trong','Kiểm tra lần lượt tên Service, selector, EndpointSlice, trạng thái Ready và cổng nghe của ứng dụng. Không cần xóa rồi dựng lại toàn bộ khi chỉ sai một nhãn.','So sánh kubectl get svc faulty,store -o wide để xem hai Service có thể chọn cùng Pod.'],
['Trích xuất chính xác','Tên trường trong JSONPath phân biệt chữ hoa và chữ thường. range lặp qua một mảng. Dấu > lưu kết quả mà không in ra màn hình, còn tee vừa lưu vừa hiện.','Tự trích xuất tên tất cả Pod trong namespace bằng cùng mẫu JSONPath.'],
['Secret và Base64','Secret tách mật khẩu/token khỏi YAML ứng dụng. Dữ liệu trong trường data lưu dạng Base64 — đây chỉ là cách mã hóa chuỗi, không thay thế phân quyền RBAC hay Encryption at Rest.','Gắn cùng Secret vào một Pod thứ hai bằng envFrom.secretRef và so sánh với secretKeyRef.'],
['Hai cấp SecurityContext','runAsUser và fsGroup có thể đặt ở cấp Pod để áp cho mọi container. Riêng capabilities (drop/add) và allowPrivilegeEscalation chỉ hợp lệ ở cấp từng container.','Thử chạy kubectl exec hardened -- touch /tmp/ok && ls -l /tmp/ok để xem UID và GID sở hữu tệp.'],
['Phân biệt Role và ClusterRole','Role chỉ có tác dụng trong 1 namespace; ClusterRole áp cho tài nguyên cấp cụm (nodes, persistentvolumes) hoặc mọi namespace. KubeConfig ghép cluster + user + context.','Chạy kubectl auth can-i get pv --as=system:serviceaccount:cka-study:cluster-auditor để kiểm tra quyền đọc PV.'],
['Init Container vs Native Sidecar','Init Container thường chạy tuần tự và phải kết thúc thành công (Exit 0) trước khi container chính khởi động. Native Sidecar (restartPolicy: Always) khởi động trước và tiếp tục chạy song song suốt vòng đời Pod.','Xem kubectl describe pod web-sidecar để so sánh trạng thái Running của log-agent với Completed của prepare-html.'],
['Ưu tiên lập lịch và mặc định tài nguyên','PriorityClass quyết định thứ tự xếp hàng và quyền đẩy Pod ưu tiên thấp khi thiếu tài nguyên. LimitRange tự điền request/limit mặc định cho container không tự khai báo.','Thử tạo thêm một Pod không ghi resources rồi dùng describe để thấy LimitRange tự chèn 50m/64Mi và 200m/128Mi.'],
['Tự động co giãn với HPA v2','HPA cần Metrics Server để đo CPU/RAM thực tế và cần resources.requests trên Pod để tính % tải. Mục behavior.scaleDown giúp chống dao động số replica liên tục.','Dùng kubectl explain hpa.spec.behavior.scaleDown để xem thêm các chính sách policies giảm theo phần trăm hoặc số Pod.'],
['Mở rộng API bằng CRD','CRD khai báo schema OpenAPI v3 để API server lưu trữ kiểu đối tượng tùy chỉnh vào etcd. Kết hợp thêm Custom Controller theo dõi đối tượng đó tạo thành mô hình Operator.','Chạy kubectl api-resources --api-group=cka.lab để xác nhận nhóm API mới đã đăng ký.'],
['Kỷ luật nâng cấp kubeadm','Luôn sao lưu etcd trước, chỉ nâng từng minor version một, nâng Control Plane trước (upgrade apply) rồi mới drain và nâng từng Worker (upgrade node), cuối cùng restart kubelet và uncordon.','Chuyển sang CK-X đề CKA-001 (Câu 10) để thực hành chạy lệnh kubeadm upgrade thật trên node Linux.']
]

// Các mốc xem lại lấy từ phụ đề tiếng Anh, số chương.bài và phút:giây.
const teacher=(()=>{
const prompts={
k:[
['Xem phiên bản kubectl phía máy khách.','Xác định context hiện tại và namespace mặc định của nó.','Liệt kê node kèm IP nội bộ và phiên bản runtime.','Ghi riêng tên và trạng thái node vào node.txt, đồng thời in ra màn hình.'],
['Kiểm tra bạn có quyền tạo Pod và xóa Node hay không.','Lưu phiên bản runtime của cka-control vào runtime.txt.'],
['Tạo Pod hello từ nginx:alpine, khai báo cổng 80.','Chờ hello Ready tối đa 90 giây rồi xem IP và node.','Từ trong hello, lấy các dòng HTML đầu tiên ở localhost cổng 80.'],
['Tra cấu trúc trường containers trong spec của Pod.','Tạo blue.yaml cho Pod blue, nhãn track=blue, container site dùng nginx:alpine.','Kiểm tra manifest phía server, áp dụng rồi lọc Pod theo nhãn.'],
['Tạo Deployment shop dùng nginx:alpine và đợi triển khai xong.','Tăng lên 2 replica, xem Deployment, ReplicaSet và Pod của shop.','Xóa một Pod của shop, chờ khôi phục rồi so tên các Pod.'],
['Xem nhãn của các Pod app=shop.','Tạo Service store cho shop, nhận cổng 8080 và chuyển tới 80.','Xem Service store và các EndpointSlice của nó.'],
['Hiển thị cột hệ điều hành của từng node.','Tạo Pod tiny trên Linux, container tiny dùng nginx:alpine, yêu cầu CPU 50m và giới hạn 200m.','Đợi tiny sẵn sàng, xem các sự kiện gần nhất.'],
['Tạo Pod logger dùng busybox:1.37, in order-42-ok, ngủ 2 giây và không tự khởi động lại.','Đợi Pod thành công và lưu log vào logger.txt.','Xem 15 dòng cuối mô tả Pod logger.'],
['Tạo ConfigMap settings với MODE=training.','Tạo Pod config-demo với container demo chạy nginx:alpine, nạp toàn bộ settings vào môi trường.','Chờ Pod sẵn sàng rồi đọc biến MODE bên trong.'],
['Tạo Deployment release từ nginx:alpine và chờ ổn định.','Đặt COLOR=green rồi kiểm tra tiến trình và lịch sử triển khai.','Quay lại phiên bản trước, kiểm tra tiến trình và lịch sử lần nữa.'],
['Tạo bản khai ConfigMap recovery với stage=stable trong backup.yaml và áp dụng.','Đổi stage thành broken trên cụm và xem YAML hiện tại.','Khôi phục từ backup.yaml và đọc riêng giá trị stage.'],
['Tạo ServiceAccount reader.','Tạo Role read-pods cho phép get, list và watch Pod.','Tạo RoleBinding reader-access cho reader trong namespace hiện tại rồi xem chi tiết.'],
['Liệt kê chính sách mạng trong namespace.','Tạo policy isolate-vault chọn app=vault, cô lập chiều vào và không cấp phép nguồn nào.','Xem chi tiết policy và đối chiếu PodSelector.'],
['Liệt kê các lớp lưu trữ.','Tạo PVC cache-data, lớp local-path, ReadWriteOnce, dung lượng 128Mi rồi xem trạng thái.','Tạo Pod cache dùng nginx:alpine, gắn cache-data tại /cache, đợi Ready và kiểm tra PVC.','Ghi saved vào /cache/test rồi đọc lại trong Pod.'],
['Xem địa chỉ và cổng của store.','Tạo Pod client từ busybox:1.37, ngủ 14400 giây rồi chờ Ready.','Tra tên đầy đủ của store từ client, gọi HTTP qua cổng 8080 và lưu vào response.txt.'],
['Tạo Ingress store-edge cho host store.test, tiền tố /shop, chuyển đến store cổng 8080.','Kiểm tra host, path và backend của store-edge.'],
['Xem thông tin mở rộng của node và trích phiên bản kubelet trên cka-control.','Ghi 6 bước chuẩn bị, khởi tạo, cấu hình, mạng, gia nhập và xác nhận vào plan.txt.','Đọc plan.txt kèm số dòng.'],
['Tạo tinychart phiên bản 0.1.0, thư mục templates và giá trị mặc định color là blue.','Tạo mẫu ConfigMap tên release kèm hậu tố -color, trường shade lấy từ color. Xem trước với tên sample.','Cài hoặc nâng cấp sample với color=green, liệt kê release và đọc ConfigMap.'],
['Tạo overlay sinh ConfigMap feature, tiền tố dev-, REGION=asia, tắt hậu tố hash.','Xem trước, áp dụng thư mục và đọc YAML của dev-feature.'],
['Tạo Service faulty trỏ nhầm app=old-shop, cả hai cổng là 80.','So selector, nhãn Pod và EndpointSlice của faulty.','Đổi selector thành app=shop và kiểm tra lại Service.'],
['Dùng jq lấy tên node đầu tiên từ JSON.','Lưu tên mọi node vào nodes.txt bằng JSONPath, mỗi tên một dòng rồi đọc lại.'],
['Tạo Secret db-cred chứa DB_USER=admin, DB_PASS=cka2026 và giải mã DB_PASS bằng base64 -d.','Tạo Pod secret-app gắn DB_USER qua secretKeyRef và gắn toàn bộ db-cred vào /etc/secret (readOnly).','Đợi Pod Ready, đọc biến môi trường DB_USER và tệp /etc/secret/DB_PASS trong container.'],
['Tạo Secret kiểu docker-registry tên regcred cho kho image riêng.','Tạo Pod hardened dùng imagePullSecrets, runAsUser=1000, fsGroup=2000, drop ALL và add NET_BIND_SERVICE.','Đợi Pod Ready và chạy lệnh id bên trong container để xác minh UID/GID.'],
['Tạo ServiceAccount cluster-auditor, ClusterRole node-viewer (get,list nodes & persistentvolumes) và ClusterRoleBinding node-viewer-bind.','Dùng kubectl auth can-i --as kiểm tra quyền list nodes (yes) và delete nodes (no).','Tự dựng tệp custom.kubeconfig với cluster cka-lab, user auditor, context audit-ctx và đặt làm current-context.'],
['Tạo Pod web-sidecar gồm initContainer prepare-html, native sidecar log-agent (restartPolicy: Always) và container web dùng chung emptyDir html.','Đợi Pod Ready, đọc log của log-agent bằng -c và gọi HTTP vào container web để kiểm tra trang HTML.'],
['Tạo PriorityClass high-app có value 100000.','Tạo LimitRange mem-defaults đặt default 200m/128Mi và defaultRequest 50m/64Mi cho Container.','Tạo Pod critical-web gắn priorityClassName high-app và kiểm tra trường priority cùng resources tự điền.'],
['Tạo Deployment api-scale (1 replica) có request CPU 50m, limit 150m và chờ rollout xong.','Tạo HPA autoscaling/v2 tên api-scale (min 1, max 5, CPU 60%, scaleDown stabilizationWindowSeconds 60).','Xem bảng tóm tắt và mô tả chi tiết của HPA api-scale.'],
['Đăng ký CRD widgets.cka.lab (kind Widget, shortNames wd, spec.tier & spec.replicas).','Tra cấu trúc widget.spec bằng kubectl explain rồi tạo đối tượng Widget demo-widget (tier gold, replicas 3).','Liệt kê bằng tên viết tắt wd và trích xuất tier:replicas bằng jsonpath.'],
['Xem thông tin node và phiên bản kubelet hiện tại của cụm.','Ghi đủ 7 bước quy trình chuẩn nâng cấp cụm kubeadm (Control Plane trước, Worker sau) vào upgrade-runbook.txt.','Đọc lại tệp upgrade-runbook.txt kèm số dòng để đối chiếu thứ tự.']
],
m:[
['Xác nhận hostname, IP eth0, containerd, chuyển tiếp IPv4 và thư mục /opt/cka.',...Array(3).fill('Kiểm tra tổng kiểm trong /opt/cka, cài ba công cụ vào /usr/bin, bật tự khởi động kubelet và xem phiên bản kubeadm.')],
['So image cần cho v1.37.0 với kho image của runtime.','Tạo /root/init.yaml cho kadm-cp theo ba dải mạng vừa học. Mở gợi ý nếu cần thông số riêng cho Docker.','Kiểm tra cấu hình và chạy preflight trước khi khởi tạo.'],
['Khởi tạo từ /root/init.yaml, không in token và khóa chứng chỉ.','Đặt admin.conf vào kubeconfig của root với quyền 0600 rồi xem node.','Kiểm tra static manifest, API readiness và Pod hệ thống.'],
['Xem POD_SUBNET, áp dụng /opt/cka/kindnet.yaml và đợi kadm-cp Ready.','Xem node kèm IP và các DaemonSet hệ thống.'],
['Tạo lệnh gia nhập với token có hạn 30 phút.','Dùng lệnh gia nhập từ control plane trên worker 1.','Dùng lệnh gia nhập còn hạn trên worker 2.','Đợi các node Ready, đếm đủ ba máy rồi kiểm tra vị trí Pod hệ thống.'],
['Gắn vai trò worker và nhãn pool=blue cho w1, pool=green cho w2.','Xem cột pool rồi lọc riêng nhóm green.'],
['Tạo Deployment web với 4 bản nginx:alpine, nhãn app=web, ưu tiên trải theo hostname với maxSkew 1.','Chờ rollout hoàn tất và xem cột NODE của các Pod web.'],
['Tạo PDB web-budget cho app=web, giữ ít nhất 3 Pod sẵn sàng.','Xem trạng thái và chi tiết ngân sách gián đoạn.'],
['Khóa lịch mới trên kadm-w1 rồi kiểm tra các node.','Liệt kê riêng các Pod web còn ở kadm-w1.'],
['Rút workload khỏi kadm-w1, bỏ qua DaemonSet, chờ tối đa 180 giây.','Kiểm tra rollout, mọi Pod còn trên w1 và nơi chạy của bốn bản web.'],
['Khởi động lại kubelet trên w1, kiểm tra dịch vụ và 6 dòng nhật ký cuối.','Chờ w1 Ready, cho phép nhận Pod mới rồi kiểm tra các node.','Khởi động lại Deployment web theo đợt, chờ hoàn tất rồi kiểm tra phân bố.'],
['Đặt taint dedicated=labs với hiệu ứng NoSchedule trên kadm-w2.','Tạo Pod reserved dùng busybox:1.37 ngủ 86400 giây, chọn pool=green và dung nạp đúng taint.','Đợi reserved Ready rồi xác nhận node đích.'],
['Gỡ taint vừa đặt, tạo Service web-internal cho web qua cổng 80.','Từ reserved, gọi HTTP qua tên web-internal với thời gian chờ 5 giây.','Lấy IP một Pod web ở w1, in IP rồi gọi trực tiếp từ reserved.']
]}
function hint(kind,i,j,content){
 return '<p class="stepTask">'+esc(prompts[kind][i][j])+'</p>'+reveal(j,content+explain(kind,i,j))
}
function reveal(j,content){
 return '<details class="stepHint"><summary><span>Gợi ý</span><span>Ẩn gợi ý</span><small> · Bước '+(j+1)+'</small></summary>'+content+'</details>'
}
const theory={
k:[
['07.16 05:06','kubectl → context → API server','Bạn có thể cài kubectl trên máy chưa hề có cụm. Khi đọc node, chương trình tra context để lấy địa chỉ máy chủ và danh tính. Namespace giới hạn phạm vi mặc định của Pod, còn Node là tài nguyên toàn cụm.','Nếu --client hiện phiên bản nhưng get nodes bị từ chối thì có nên cài lại kubectl?','Chưa. Kiểm tra current-context trước. Forbidden thường nghĩa là API đã nhận yêu cầu nhưng danh tính không đủ quyền. Connection refused gợi ý kiểm tra endpoint và máy chủ.'],
['02.09 00:48','Yêu cầu tạo Pod đi qua đâu?','API server kiểm tra yêu cầu rồi lưu Pod chưa có node. Scheduler quan sát Pod, lọc các node phù hợp và ghi lựa chọn qua API. Kubelet trên máy đó gọi runtime qua CRI để chạy container rồi báo tình trạng về.','Nếu Pod đã có tên nhưng NODE còn trống, ai chưa hoàn tất việc?','Kiểm tra sự kiện FailedScheduling trước. Nếu đã có NODE nhưng chưa chạy, chuyển sang kiểm tra kubelet, image, volume và mạng của máy đó.'],
['02.14 04:10','Một Pod, một không gian mạng','Image chứa tệp và chương trình. Container là một lần chạy image. Pod giữ một hoặc nhiều container chia sẻ mạng, nên localhost trong lệnh exec trỏ vào chính Pod hello. --port=80 chỉ khai báo cổng dự kiến, ứng dụng phải thực sự lắng nghe.','Nếu bỏ kubectl exec và chạy wget trực tiếp trong terminal thì sao?','Bạn sẽ gọi localhost của terminal. Muốn kiểm chứng máy chủ bên trong Pod, chạy wget sau dấu -- của exec. Muốn gọi từ Pod khác, dùng IP Pod hoặc Service.'],
['02.15 01:42','Đọc YAML từ ngoài vào trong','kind chọn loại tài nguyên. metadata.name định danh nó trong namespace còn labels dùng để tìm theo nhóm. spec.containers là danh sách, vì vậy một Pod có thể chứa nhiều container. Mỗi container cần tên riêng.','Sau dry-run thành công có thấy Pod mới trong danh sách không?','Chưa. Server kiểm tra yêu cầu mà không lưu. Bước apply thật mới tạo hoặc cập nhật. Nếu kết quả lọc rỗng, kiểm tra nhãn track trong metadata.'],
['02.24 02:16','Ai tạo lại Pod đã xóa?','Deployment quản lý phiên bản mẫu Pod. ReplicaSet ứng với mẫu đang chạy duy trì số bản sao. Khi xóa một Pod, số hiện có thấp hơn mức mong muốn nên controller tạo đối tượng mới. Kubelet chỉ chăm sóc Pod được giao trên máy mình.','Có hai Pod, xóa một Pod rồi đợi. Liệu còn một hay hai?','Sẽ trở về hai nếu đủ tài nguyên. So tên và AGE để nhận ra Pod mới. Muốn giảm lâu dài hãy đổi replicas của Deployment.'],
['02.30 02:16','Một địa chỉ cho nhiều Pod','Tên store trỏ đến Service có địa chỉ nội bộ ổn định trong vòng đời Service. Selector chọn Pod theo app=shop. EndpointSlice ghi địa chỉ các backend cùng trạng thái sẵn sàng. Client dùng cổng Service, sau đó lưu lượng tới cổng ứng dụng.','Nginx nghe cổng 80. Client phải gọi 80 hay 8080?','Gọi store:8080. Service chuyển tới 80 của Pod. Nếu tên phân giải được nhưng không vào được, so selector, endpoint Ready và targetPort.'],
['03.17 02:41','CPU được tính như thế nào?','1000m tương ứng một CPU. Scheduler dùng request 50m để xét chỗ trên máy Linux. Khi chạy, container có thể dùng thêm tới giới hạn 200m nếu có sẵn CPU. Vượt hạn mức CPU thường bị giảm thời gian chạy.','Node còn 40m CPU theo requests, nhưng CPU thực tế đang rảnh. Pod có vừa không?','Không vừa theo yêu cầu 50m. Xem Events của Pod để phân biệt Insufficient cpu với lỗi không khớp nhãn node.'],
['04.06 00:55','Ứng dụng kể gì, Kubernetes thấy gì?','logs đọc đầu ra của tiến trình trong container. describe cho biết tình trạng đối tượng và Events như tải image, tạo container hay lỗi lập lịch. Lệnh ngắn có thể kết thúc thành công trước lúc bạn mở log.','Pod logger đã Completed thì có phải bị lỗi?','Không. sleep kết thúc và tiến trình trả mã 0. Với restartPolicy Never, Pod có thể ở Succeeded. Tìm dòng order-42-ok trong logs và tệp đã lưu.'],
['05.12 04:10','Cấu hình đi vào tiến trình khi nào?','ConfigMap giữ cặp khóa và giá trị tách khỏi image. envFrom nạp các khóa hợp lệ vào môi trường lúc khởi động container. Đây là cách dùng cùng image với cấu hình khác nhau. Dữ liệu bí mật cần cơ chế quản lý riêng.','Sửa MODE trong ConfigMap thì printenv của container đang chạy có đổi ngay?','Không. Biến môi trường đã được nạp. Hãy tạo lại Pod dùng cấu hình mới khi muốn cập nhật. Gắn ConfigMap thành volume có cơ chế cập nhật khác.'],
['05.03 01:05','Mỗi revision lưu điều gì?','set env sửa mẫu Pod, tạo rollout mới. Deployment điều chỉnh ReplicaSet để dần thay thế Pod cũ. history giúp bạn định vị các phiên bản mẫu còn lưu.','undo có khôi phục luôn dữ liệu trong cơ sở dữ liệu không?','Không. Lệnh quay lại mẫu Pod cũ còn trong lịch sử. Kiểm tra COLOR trong mẫu và trạng thái rollout. Dữ liệu ứng dụng phải có quy trình khôi phục riêng.'],
['06.10 00:53','Khôi phục đúng phạm vi','Bài này tạo một tệp khai báo ConfigMap ở trạng thái tốt, cố tình sửa dữ liệu trên cụm rồi áp dụng lại tệp. Tách bản khai tốt khỏi trạng thái hỏng là điều kiện để khôi phục được.','Nếu ghi đè backup.yaml bằng trạng thái broken thì apply có giúp gì?','Bạn sẽ áp dụng lại trạng thái hỏng. Cần giữ bản tốt ở nơi độc lập. Tệp này chỉ khôi phục một ConfigMap, chưa sao lưu etcd hay dữ liệu volume.'],
['07.22 02:18','Ai được làm gì và ở đâu?','ServiceAccount reader đại diện cho một ứng dụng. Role gom động từ và loại tài nguyên trong một namespace. RoleBinding gắn Role với danh tính. get đọc một đối tượng, list liệt kê, watch nhận thay đổi.','Chỉ tạo Role read-pods thì reader đã có quyền từ Role này chưa?','Chưa. Cần RoleBinding trỏ đúng Role và đúng namespace của reader. Binding trong bài không cấp delete, cũng không cấp quyền đọc log qua pods/log.'],
['07.38 05:19','Tách đối tượng được bảo vệ và nguồn kết nối','podSelector chọn Pod đích có nhãn app=vault trong namespace. policyTypes chỉ chọn chiều vào. ingress rỗng không thêm bất kỳ nguồn nào được phép. Các quy tắc cho phép từ policy khác vẫn cộng dồn.','Nếu chưa có Pod app=vault thì manifest có lỗi không?','Vẫn hợp lệ, hiện chưa chọn Pod nào. describe xác nhận cấu hình. Muốn kết luận gói tin bị chặn phải có plugin thực thi và phép thử kết nối đến đúng Pod.'],
['08.08 02:00','Từ yêu cầu dung lượng đến thư mục','PVC mô tả nhu cầu 128 MiB. StorageClass chỉ ra cách cấp vùng lưu trữ. Một PV phù hợp được liên kết với PVC. Pod tham chiếu claim, rồi volumeMounts đưa dữ liệu vào đường dẫn /cache trong container.','PVC vừa tạo còn Pending có luôn là lỗi?','Xem volumeBindingMode. Với WaitForFirstConsumer, hệ thống đợi Pod sử dụng để chọn nơi cấp phù hợp. ReadWriteOnce giới hạn ghi trên một node. local-path không bảo vệ khỏi mất node.'],
['09.25 03:00','Hai phép thử cho hai tầng','CoreDNS trả lời truy vấn tên Service. Tên ngắn store dùng namespace của Pod khách. Tên đầy đủ thêm namespace, svc và miền cụm. Sau khi có IP, wget mới mở kết nối TCP và gửi HTTP.','nslookup thành công nhưng wget lỗi, bạn kiểm tra gì tiếp?','Đã xác nhận DNS cho tên vừa hỏi. Kiểm tra cổng 8080, EndpointSlice, readiness và chính sách mạng. Nếu khác namespace, thử tên đầy đủ trong cả hai lệnh.'],
['09.29 09:00','Ai nhận yêu cầu HTTP?','Ingress mô tả quy tắc định tuyến theo host và đường dẫn. Controller đọc quy tắc và cấu hình nơi tiếp nhận HTTP. Backend trỏ tới cổng Service, rồi Service chọn các Pod.','Tạo thành công Ingress có tự tạo bản ghi DNS store.test không?','Không. Cần controller xử lý lớp Ingress, địa chỉ truy cập và phân giải tên phù hợp. Bài này chấm quy tắc. Đường dẫn /shop cũng cần ứng dụng hỗ trợ hoặc cơ chế viết lại phù hợp.'],
['10.03 03:10','Dựng cụm và duy trì cụm','init khởi tạo control plane đầu tiên. CNI cho phép các Pod giao tiếp. join đưa worker vào cụm đã có. Thêm worker tăng chỗ chạy Pod nhưng chưa nhân bản API server và etcd.','Một control plane và hai worker có chịu được mất control plane?','Pod cũ có thể tiếp tục chạy nhưng API và điều phối mới bị ảnh hưởng. HA thường cần endpoint chung, nhiều control plane và đa số thành viên etcd còn liên lạc. Bài này ghi kế hoạch, phần kubeadm mới chạy trên ba máy lab.'],
['12.06 02:08','Chart, values và release','Chart là gói chứa mẫu và giá trị mặc định. Helm kết hợp hai phần này thành manifest. Mỗi lần cài với một tên riêng tạo một release để sau này nâng cấp hoặc quay lại.','Vì sao template thấy blue nhưng ConfigMap trên cụm lại là green?','Lúc xem thử bạn dùng giá trị mặc định. Khi cài, --set ghi đè color cho release sample. helm get values sample cho biết giá trị do bạn truyền.'],
['13.04 02:19','Biến đổi YAML trước khi gửi','Kustomize đọc kustomization.yaml, sinh ConfigMap từ literals và thêm tiền tố tên. Thường dùng một bộ YAML cơ sở và các overlay cho từng môi trường. Bài nhỏ này chỉ dùng generator.','Tại sao tên chính xác là dev-feature?','namePrefix thêm dev-. Tùy chọn disableNameSuffixHash tắt hậu tố băm. Vì thế thay đổi dữ liệu vẫn giữ tên và sẽ không tự tạo một tham chiếu tên mới cho Pod.'],
['14.02 01:28','Kiểm tra từ Service về tận ứng dụng','Service tồn tại không đảm bảo có backend. Lấy selector của Service, tìm Pod cùng nhãn rồi đối chiếu EndpointSlice và trạng thái Ready. Việc sửa một khóa sai có thể đủ để khôi phục luồng kết nối.','Sửa cổng có giải quyết được selector app=old-shop không?','Không. Selector đang chọn nhầm tập Pod. Sửa thành shop rồi kiểm tra địa chỉ backend xuất hiện. Nếu vẫn trống, xác minh Deployment bài 05 còn Pod Ready.'],
['15.03 09:07','Đi từ cấu trúc đến giá trị','get nodes trả một danh sách có trường items. Mỗi phần tử chứa metadata.name. JSONPath giúp lấy đúng trường khi đề yêu cầu tệp chỉ chứa tên, không kèm tiêu đề bảng.','Vì sao items[0] có thể đúng trong lab mà sai khi có nhiều node?','Chỉ số 0 lấy phần tử đầu. range trên items[*] lặp qua toàn bộ kết quả. Thêm xuống dòng trong mỗi vòng để hai tên không bị dính vào nhau.'],
['05.15 02:41','Biến môi trường và Volume từ Secret','Secret lưu mật khẩu, token, khóa TLS dạng Base64 trong trường data. Có thể nạp từng khóa qua secretKeyRef hoặc gắn cả Secret thành thư mục tệp chỉ đọc (readOnly: true) để ứng dụng đọc trực tiếp.','Khi sửa một giá trị trong Secret, cách gắn nào tự cập nhật trong Pod đang chạy?','Gắn dạng Volume sẽ tự đồng bộ tệp sau một khoảng ngắn (trừ khi dùng subPath), còn biến môi trường chỉ nạp lúc container khởi động.'],
['07.35 03:12','Bảo mật ở cấp Pod và cấp Container','imagePullSecrets giúp kubelet xác thực khi tải image từ private registry. securityContext ở cấp Pod đặt UID/fsGroup chung, còn allowPrivilegeEscalation và Linux capabilities phải đặt ngay trong container.','Nếu đặt capabilities ở spec.securityContext cấp Pod thì có hợp lệ không?','Không. Kubernetes chỉ chấp nhận trường capabilities bên trong từng phần tử của spec.containers[].securityContext.'],
['07.25 02:40','Quyền toàn cụm và tệp KubeConfig','Tài nguyên như Node, PersistentVolume hay Namespace không nằm trong namespace nào nên bắt buộc dùng ClusterRole + ClusterRoleBinding. KubeConfig cho phép lưu nhiều hồ sơ kết nối độc lập bằng cờ --kubeconfig.','Có thể kết hợp ClusterRole với RoleBinding được không?','Được! Khi đó các quyền trong ClusterRole vẫn chỉ có hiệu lực giới hạn bên trong namespace chứa RoleBinding đó.'],
['05.22 04:15','Chuỗi khởi tạo và Native Sidecar','Init Container thường chạy xong mới đến container ứng dụng chính. Từ Kubernetes 1.28+, đặt restartPolicy: Always trong initContainers tạo thành Native Sidecar khởi động trước app chính và chạy song song bền bỉ.','Khi Pod có nhiều container, chạy kubectl logs web-sidecar không kèm -c sẽ ra sao?','Kubernetes báo lỗi yêu cầu bạn chỉ rõ tên container bằng cờ -c (ví dụ -c log-agent hoặc -c web).'],
['03.27 02:10','Xếp hàng ưu tiên và hạn mức mặc định','PriorityClass là tài nguyên cấp cụm gán trọng số ưu tiên cho Pod khi Scheduler xếp lịch. LimitRange giúp bảo vệ cụm bằng cách tự động điền CPU/RAM mặc định cho mọi container quên khai báo resources.','PriorityClass có thuộc một namespace cụ thể không?','Không. PriorityClass là tài nguyên cấp cụm (cluster-scoped), mọi namespace đều tham chiếu được qua priorityClassName.'],
['05.30 04:08','Cấu trúc HPA autoscaling/v2','HPA đọc mức tải CPU/RAM từ Metrics Server, so với resources.requests để tự tăng giảm replicas của Deployment. Khối behavior.scaleDown.stabilizationWindowSeconds là phần rất hay hỏi trong đề CKA mới.','Nếu quên khai báo resources.requests.cpu trong Deployment thì HPA theo CPU hoạt động không?','Không. HPA không có mẫu số để tính phần trăm sử dụng và sẽ hiển thị trạng thái <unknown> kèm cảnh báo FailedGetResourceMetric.'],
['07.43 03:20','Mở rộng Kubernetes với CRD','CustomResourceDefinition cho phép tạo loại đối tượng mới (như Certificate, Gateway, Widget) và quản lý bằng chính kubectl. Kết hợp thêm Custom Controller theo dõi đối tượng đó tạo thành Operator.','Sau khi apply CRD, có thể dùng ngay kubectl get bằng shortNames không?','Có. API server lập tức mở rộng đường dẫn REST mới, hỗ trợ cả kubectl get, describe và kubectl explain theo OpenAPIV3Schema.'],
['06.07 04:30','Kịch bản nâng cấp kubeadm chuẩn phòng thi','Nâng cấp cụm luôn đi từng bước minor (không nhảy 2 phiên bản), làm Control Plane trước với kubeadm upgrade apply, sau đó drain và nâng từng Worker với kubeadm upgrade node. Đừng quên daemon-reload và restart kubelet!','Lệnh nào dùng trên Control Plane chính và lệnh nào dùng trên Worker Node?','Control Plane chính chạy kubeadm upgrade apply v1.xx.x; Worker Node (và Control Plane phụ) chạy kubeadm upgrade node.']
],
m:[
['02.04 09:37','Ba công cụ, ba nhiệm vụ','kubeadm tạo cấu hình và đưa máy vào cụm. kubelet là dịch vụ chạy lâu dài trên mỗi node. Nó gọi containerd qua giao diện CRI để quản lý container. kubectl là chương trình quản trị gọi API server. Máy lab đã có Linux, systemd và containerd. Bạn tự cài ba chương trình Kubernetes.','Vừa cài xong, version chạy được nhưng kubectl get nodes vẫn lỗi. Bước nào còn thiếu?','Chưa có control plane lẫn kubeconfig. Trước init hay join, kiểm tra bộ cài và containerd trên từng máy là đủ. Trạng thái enabled của kubelet chỉ nói về tự khởi động.'],
['11.04 08:43','Vì sao cần ba dải địa chỉ?','172.29.244.10 là IP thật của node điều khiển trong mạng Docker. 10.244.0.0/16 cấp địa chỉ cho Pod. 10.108.0.0/16 dành cho IP ảo của Service. Dải chồng lấn có thể khiến gói tin đi sai đường. Đây là cấu hình riêng cho lab.','validate thành công đã chứng minh đủ CPU, cổng trống và runtime hoạt động chưa?','Chưa. validate kiểm tra cấu hình. preflight kiểm tra môi trường trước khi khởi tạo. Các thiết lập cgroupRoot, swap và conntrack đã điều chỉnh cho node trong Docker, không nên sao chép nguyên sang VM.'],
['11.04 13:14','Khi chưa có API, ai chạy API server?','kubeadm tạo chứng chỉ, kubeconfig và manifest cho các static Pod. Kubelet đọc tệp cục bộ và nhờ containerd khởi chạy etcd, API server, scheduler và controller manager. API server dùng etcd lưu trạng thái cụm. Vì vậy việc khởi động không phụ thuộc vào scheduler sẵn có.','Nếu API không trả lời, dùng kubectl logs có đáng tin không?','kubectl cần API. Trên kadm-cp hãy xem systemctl status kubelet, rồi crictl ps -a và crictl logs với ID container lỗi. Kiểm tra manifest ở /etc/kubernetes/manifests. Đừng chạy lại init khi chưa rõ nguyên nhân.'],
['11.04 19:02','API hoạt động nhưng node vẫn NotReady','Node đã đăng ký, nhưng runtime cần plugin mạng để tạo môi trường mạng cho Pod. Kindnet triển khai tác nhân trên các node. CNI cấu hình giao diện và đường đi cho lưu lượng Pod. CoreDNS cũng cần mạng để chạy như Pod thông thường.','Nếu /readyz trả ok còn node NotReady, hai kết quả có mâu thuẫn không?','Hai phép thử đo hai đối tượng khác nhau. Xem Conditions bằng kubectl describe node kadm-cp. Nếu có NetworkPluginNotReady, kiểm tra CNI và Pod kindnet trước khi nghĩ đến việc cài lại.'],
['11.04 23:56','Worker tin control plane bằng cách nào?','join chỉ ra endpoint API. Hash khóa công khai của CA giúp xác nhận cụm đích. Token hỗ trợ quá trình đăng ký ban đầu để kubelet xin thông tin xác thực riêng. Sau đó mỗi kubelet duy trì trạng thái của chính node mình.','Chỉ thấy hai dòng Ready sau khi gọi wait --all, đã đủ ba máy chưa?','Chưa. --all chỉ đợi những node đã tồn tại. Đếm đủ kadm-cp, kadm-w1 và kadm-w2. Nếu thiếu, xem lỗi join ngay tại worker đó. Không gửi token hoặc admin.conf cho người khác.'],
['03.06 03:13','Nhãn mô tả máy, bộ chọn tìm máy','Nhãn là cặp khóa và giá trị. pool có giá trị blue hoặc green để phân nhóm. Khóa node-role.kubernetes.io/worker giúp kubectl hiển thị vai trò worker. Chỉ thêm nhãn không tự chuyển Pod, tạo quyền hay cài thêm thành phần.','Muốn thấy cả hai màu và muốn thấy riêng nhóm xanh lá, dùng cùng một cờ được không?','-L pool thêm cột để so sánh. -l pool=green lọc dòng phù hợp. Nhớ phân biệt chữ L hoa và l thường.'],
['02.11 02:05','Bốn bản sao được chia ra sao?','Scheduler xét các máy hợp lệ cho từng Pod mới. topologyKey lấy hostname làm miền phân bố. labelSelector đếm các Pod app=web. maxSkew=1 đặt mục tiêu chênh lệch nhỏ. ScheduleAnyway ưu tiên nơi giúp cân bằng nhưng vẫn cho phép đặt khi ít lựa chọn.','Nếu chỉ còn một worker nhận Pod, bốn Pod có thể chạy trên cùng máy không?','Có nếu đủ tài nguyên và thỏa các điều kiện bắt buộc. Quy tắc mềm giúp bài drain tiếp theo thực hiện được. Luôn xem cột NODE thay vì suy ra vị trí từ replicas.'],
['06.03 02:55','Có thể gián đoạn bao nhiêu Pod?','PDB bảo vệ một nhóm Pod khi có yêu cầu eviction tự nguyện như drain. Với 4 Pod khỏe và minAvailable bằng 3, thường cho phép gián đoạn thêm 1. Khi Pod thay thế chưa Ready, ngân sách có thể về 0.','PDB có đảm bảo luôn còn ba bản khi worker đột ngột mất điện không?','Không. Sự cố đột ngột vẫn làm mất Pod. PDB điều tiết yêu cầu eviction, không ngăn trực tiếp việc xóa Pod. Xem ALLOWED DISRUPTIONS trước khi bảo trì.'],
['06.03 03:51','Ready và SchedulingDisabled cùng đúng','Ready nói về sức khỏe node. cordon đánh dấu spec.unschedulable để scheduler tránh đặt workload thông thường lên máy. Các Pod đang chạy vẫn ở đó. Đây là thời điểm an toàn để kiểm kê trước khi rút workload.','Vẫn thấy web trên kadm-w1 sau cordon có nghĩa lệnh thất bại?','Không. Dùng get nodes xác nhận lập lịch đã bị khóa, rồi dùng field-selector để xem những Pod vẫn cần xử lý. Bước drain mới yêu cầu đưa chúng ra.'],
['06.03 03:06','Drain thay Pod như thế nào?','drain khóa lập lịch rồi yêu cầu trục xuất Pod. Pod cũ kết thúc, ReplicaSet tạo bản khác để bù số lượng, scheduler chọn worker còn lại. Pod mới có UID và thường có IP khác. PDB có thể khiến quá trình phải đợi.','Sau khi drain vẫn thấy kindnet trên worker 1, có phải chạy lại?','DaemonSet duy trì tác nhân trên máy. --ignore-daemonsets cho phép bỏ qua chúng. Hãy kiểm tra web đã đủ bốn bản ở worker 2, sau đó chờ bài 10 tự chấm để lưu mốc kubelet trước khi sang bài 11.'],
['06.03 03:38','Mở lại máy có tự cân bằng tải?','Khởi động lại kubelet thay tiến trình quản lý trên worker. uncordon cho phép máy nhận Pod mới. Scheduler không tự dời các Pod khỏe đang chạy ở máy kia. rollout restart thay đổi mẫu Pod để Deployment lần lượt tạo các bản mới có cơ hội phân bố lại.','Nếu uncordon xong vẫn thấy cả bốn web trên worker 2, nên kiểm tra gì?','Xem node đã Ready và hết SchedulingDisabled, sau đó xem rollout đã tạo Pod mới chưa. Kiểm tra replica sẵn sàng trước khi tiếp tục. Ngân sách PDB không thay thế cấu hình rolling update.'],
['03.09 05:02','Được phép vào khác với phải vào','Taint NoSchedule trên worker 2 chặn Pod mới không có toleration phù hợp. Toleration giúp Pod reserved vượt qua điều kiện này. nodeSelector pool=green mới buộc nó chọn máy có nhãn green trong các máy hợp lệ.','Giữ toleration nhưng bỏ nodeSelector thì reserved có chắc ở worker 2?','Không. Nó cũng có thể chạy trên worker 1. Nếu chỉ giữ selector và bỏ toleration, Pod có thể Pending. Các Pod web đã ở worker 2 không bị NoSchedule đuổi đi.'],
['09.22 05:18','Tách lỗi DNS, Service và đường mạng Pod','Từ reserved trên worker 2, tên web-internal được DNS phân giải thành địa chỉ Service. Cơ chế định tuyến Service chọn một backend. Lần thử thứ hai lấy chính xác IP Pod ở worker 1 để bắt buộc gói tin đi qua hai máy.','Nếu gọi IP Pod thành công nhưng tên Service thất bại, đã kết luận chắc lỗi DNS chưa?','Chưa. Thử nslookup web-internal từ reserved. Nếu tên đúng, so port, selector và EndpointSlice. Nếu IP trực tiếp cũng lỗi, kiểm tra Pod, cổng lắng nghe, NetworkPolicy và đường mạng.']
]}
const extra={
m:[
[
[
'<code>hostname</code>: in ra tên máy hiện tại (ví dụ <code>kadm-cp</code>) để chắc chắn bạn không gõ nhầm sang máy khác.',
'<code>;</code> (dấu chấm phẩy trong Bash): ngăn cách 2 lệnh trên cùng 1 dòng — lệnh sau vẫn chạy kể cả lệnh trước lỗi.',
'<code>ip -4 addr show eth0</code>: lệnh mạng trên Linux dùng xem địa chỉ IPv4 (<code>-4</code>) của card mạng <code>eth0</code>.',
'<code>systemctl is-active containerd</code>: <code>systemctl</code> là công cụ quản lý dịch vụ nền (systemd) trên Linux; <code>is-active</code> kiểm tra xem container runtime <code>containerd</code> có đang chạy (<code>active</code>) hay không.',
'<code>cat /proc/sys/net/ipv4/ip_forward</code>: <code>cat</code> dùng để đọc nội dung tệp. Tệp này của nhân Linux phải có giá trị <code>1</code> để máy cho phép chuyển tiếp gói tin mạng giữa các Pod.',
'<code>ls /opt/cka</code>: <code>ls</code> (list) liệt kê các tệp cài đặt đã chuẩn bị sẵn trong thư mục <code>/opt/cka</code>.'
],
[
'<code>cd /opt/cka</code>: chuyển (change directory) vào thư mục <code>/opt/cka</code>.',
'<code>&&</code> (AND trong Bash): nối hai lệnh — lệnh đứng sau <b>chỉ chạy khi lệnh đứng trước thành công</b> (mã thoát = 0). An toàn hơn dấu <code>;</code> khi cài đặt.',
'<code>sha256sum -c SHA256SUMS</code>: tính mã băm SHA-256 của các tệp binary rồi đối chiếu (<code>-c</code> = check) với tệp <code>SHA256SUMS</code> để đảm bảo tệp không bị hỏng hay chỉnh sửa.',
'<code>install -m 0755 kubeadm kubelet kubectl /usr/bin/</code>: lệnh <code>install</code> của Linux vừa sao chép 3 chương trình vào <code>/usr/bin/</code> (thư mục hệ thống để gõ lệnh ở đâu cũng chạy được), vừa gán quyền <code>0755</code> (chủ sở hữu đọc/ghi/chạy, người khác đọc/chạy).',
'<code>systemctl enable kubelet</code>: đăng ký để dịch vụ <code>kubelet</code> tự khởi động cùng hệ điều hành (chưa cần chạy thành công ngay vì chưa có cấu hình cụm).',
'<code>kubeadm version -o short</code>: in ngắn gọn (<code>-o short</code>) phiên bản <code>kubeadm</code> để xác nhận cài đặt thành công.'
],
[
'Mỗi node Linux (<code>kadm-w1</code>) có ổ đĩa và hệ điều hành riêng biệt nên phải chạy lại đúng chuỗi cài đặt trên <code>kadm-w1</code>.',
'<code>sha256sum -c SHA256SUMS</code> phải hiện đủ 3 dòng <code>OK</code> trước khi bước <code>install</code> phía sau dấu <code>&&</code> được thực thi.',
'<code>systemctl enable kubelet</code> chỉ bật chế độ tự chạy; <code>kubelet</code> sẽ thực sự ổn định sau khi bạn chạy <code>kubeadm join</code> ở bài ghép worker.'
],
[
'Tương tự <code>kadm-w1</code>, node <code>kadm-w2</code> cũng cần có <code>kubelet</code> và <code>kubeadm</code> riêng để tham gia cụm.',
'Việc cài thêm <code>kubectl</code> trên worker chỉ để tiện học; thực tế worker không có tệp quyền quản trị <code>admin.conf</code> nên không tự điều khiển cụm được.',
'So sánh đầu ra <code>kubeadm version -o short</code> trên cả 3 máy để đảm bảo cùng phiên bản.'
]
],
[
[
'<code>kubeadm config images list --kubernetes-version v1.37.0</code>: liệt kê toàn bộ danh sách container image mà control plane cần (API server, etcd, scheduler, controller-manager, CoreDNS, pause...).',
'<code>crictl images</code>: <code>crictl</code> là công cụ dòng lệnh nói chuyện trực tiếp với container runtime (<code>containerd</code>) qua chuẩn CRI — giống <code>docker images</code> nhưng dành cho Kubernetes. Lệnh này kiểm tra các image đã tải sẵn trên máy.'
],
[
'<code>cat > /root/init.yaml <<\'EOF\' ... EOF</code>: tạo/ghi đè tệp <code>/root/init.yaml</code> bằng toàn bộ nội dung nằm giữa hai chữ <code>EOF</code> (gọi là <b>Here-Document</b> trong Bash; ngoặc đơn quanh <code>\'EOF\'</code> ngăn Bash tự thay thế biến có dấu <code>$</code>).',
'<code>---</code>: dấu phân tách nhiều tài liệu YAML trong cùng một tệp (ở đây gồm 4 khối: <code>InitConfiguration</code>, <code>ClusterConfiguration</code>, <code>KubeletConfiguration</code>, <code>KubeProxyConfiguration</code>).',
'<code>advertiseAddress</code> & <code>criSocket</code>: khai báo IP của API server và đường dẫn socket để kubelet giao tiếp với <code>containerd</code>.',
'<code>podSubnet</code> / <code>serviceSubnet</code>: dải IP nội bộ dành riêng cho Pod và Service (không được trùng IP mạng máy chủ).',
'<code>cgroupDriver: systemd</code> & <code>failSwapOn: false</code>: dùng chung cgroup driver với <code>containerd</code> và cho phép kubelet chạy trong môi trường WSL có swap.'
],
[
'<code>kubeadm config validate --config /root/init.yaml</code>: kiểm tra cú pháp YAML và tên trường hợp lệ trước khi chạy thật.',
'<code>kubeadm init phase preflight --config /root/init.yaml</code>: chạy riêng bước kiểm tra điều kiện hệ thống (cổng mạng, CPU/RAM, runtime...) mà chưa khởi tạo cụm thật. Nếu có <code>ERROR</code> cần sửa trước.'
]
],
[
[
'<code>kubeadm init --config /root/init.yaml</code>: khởi tạo toàn bộ máy điều khiển (control plane: API server, etcd, scheduler, controller manager) theo tệp cấu hình.',
'<code>--skip-token-print</code> và <code>--skip-certificate-key-print</code>: ẩn chuỗi token bí mật khỏi màn hình terminal (để an toàn, lát nữa sẽ tự tạo token ngắn hạn riêng).'
],
[
'<code>mkdir -p /root/.kube</code>: <code>mkdir</code> tạo thư mục; cờ <code>-p</code> giúp tạo cả thư mục cha nếu chưa có và không báo lỗi nếu thư mục đã tồn tại.',
'<code>install -m 0600 /etc/kubernetes/admin.conf /root/.kube/config</code>: sao chép tệp khóa quản trị <code>admin.conf</code> vào vị trí mặc định mà <code>kubectl</code> tự tìm, với quyền <code>0600</code> (chỉ chủ sở hữu <code>root</code> được đọc/ghi).',
'<code>kubectl get nodes</code>: kiểm tra <code>kubectl</code> đã gọi được API server vừa dựng hay chưa.'
],
[
'<code>ls /etc/kubernetes/manifests</code>: xem 4 tệp YAML của Static Pod (<code>kube-apiserver</code>, <code>etcd</code>, <code>kube-scheduler</code>, <code>kube-controller-manager</code>) do kubelet tự khởi chạy trực tiếp.',
'<code>kubectl get --raw=/readyz; echo</code>: <code>--raw</code> gửi yêu cầu HTTP trực tiếp tới endpoint kiểm tra sức khỏe <code>/readyz</code> của API server; <code>echo</code> in thêm dấu xuống dòng cho dễ nhìn.',
'<code>kubectl get pods -n kube-system</code>: <code>-n</code> (<code>--namespace</code>) xem các Pod hệ thống trong namespace <code>kube-system</code>.'
]
],
[
[
'<code>grep -A1 POD_SUBNET /opt/cka/kindnet.yaml</code>: <code>grep</code> là công cụ tìm dòng chứa chữ khớp mẫu trong tệp; cờ <code>-A1</code> (After 1) in thêm <b>1 dòng ngay phía sau</b> dòng khớp để thấy giá trị CIDR của <code>POD_SUBNET</code>.',
'<code>kubectl apply -f /opt/cka/kindnet.yaml</code>: áp dụng tệp cấu hình plugin mạng CNI (Kindnet) vào cụm.',
'<code>kubectl wait --for=condition=Ready node/kadm-cp --timeout=120s</code>: tự động chờ đến khi node <code>kadm-cp</code> chuyển sang trạng thái <code>Ready</code> (tối đa 120 giây).'
],
[
'<code>kubectl get nodes -o wide</code>: cờ <code>-o wide</code> mở rộng bảng kết quả để hiện thêm cột IP, hệ điều hành và phiên bản runtime.',
'<code>kubectl get ds -n kube-system</code>: <code>ds</code> là tên viết tắt của <code>daemonset</code> — tài nguyên đảm bảo mỗi node đều chạy 1 bản sao Pod (như <code>kindnet</code> và <code>kube-proxy</code>).'
]
],
[
[
'<code>kubeadm token create</code>: tạo một mã token mới để node worker xác thực khi gia nhập cụm.',
'<code>--ttl 30m</code>: giới hạn thời gian sống (Time To Live) của token là 30 phút để an toàn; hết hạn không ảnh hưởng đến node đã join xong.',
'<code>--print-join-command</code>: tự in sẵn nguyên câu lệnh <code>kubeadm join ...</code> kèm địa chỉ API và mã băm chứng chỉ CA.'
],
[
'Chạy câu lệnh <code>kubeadm join ...</code> trên <code>kadm-w1</code> để cấu hình <code>kubelet</code> của worker 1 kết nối về control plane ở cổng <code>6443</code>.',
'Không chạy <code>kubeadm init</code> trên worker và không sao chép <code>admin.conf</code> sang worker.'
],
[
'Chạy cùng lệnh <code>kubeadm join ...</code> trên <code>kadm-w2</code> (một token có thể dùng cho nhiều worker trong thời gian còn hạn 30 phút).'
],
[
'<code>kubectl wait --for=condition=Ready nodes --all --timeout=120s</code>: chờ toàn bộ các node (<code>--all</code>) đều sẵn sàng <code>Ready</code>.',
'<code>kubectl -n kube-system get pods -o wide</code>: kiểm tra xem trên cả 3 node đã có đủ Pod mạng (<code>kindnet</code>, <code>kube-proxy</code>) và <code>coredns</code> đang chạy hay chưa.'
]
],
[
[
'<code>kubectl label node kadm-w1 pool=blue ...</code>: gắn các cặp nhãn <code>key=value</code> lên đối tượng Node để sau này phân nhóm chọn máy.',
'<code>node-role.kubernetes.io/worker=worker</code>: nhãn quy ước giúp cột <code>ROLES</code> trong <code>kubectl get nodes</code> hiển thị chữ <code>worker</code> thay vì <code>&lt;none&gt;</code>.',
'<code>--overwrite</code>: cho phép ghi đè nếu nhãn cùng tên đã tồn tại trước đó (không có cờ này sẽ báo lỗi).'
],
[
'<code>kubectl get nodes -L pool</code>: cờ <code>-L</code> (chữ hoa) <b>thêm một cột mới</b> mang tên <code>POOL</code> vào bảng để nhìn nhanh giá trị nhãn của từng node.',
'<code>kubectl get nodes -l pool=green</code>: cờ <code>-l</code> (chữ thường = label selector) <b>lọc</b> chỉ giữ lại các node có đúng nhãn <code>pool=green</code>.'
]
],
[
[
'<code>kubectl apply -f - <<\'EOF\' ... EOF</code>: cờ <code>-f -</code> nghĩa là đọc YAML từ đầu vào chuẩn (stdin) thay vì từ tệp lưu sẵn trên đĩa.',
'<code>topologySpreadConstraints</code>: quy tắc yêu cầu Scheduler rải đều các Pod ra nhiều node khác nhau theo <code>topologyKey: kubernetes.io/hostname</code> với độ chênh lệch tối đa <code>maxSkew: 1</code>.',
'<code>whenUnsatisfiable: ScheduleAnyway</code>: ưu tiên rải đều nhưng nếu 1 node bị bảo trì vẫn cho phép dồn Pod sang node còn lại thay vì bị treo Pending.',
'<code>imagePullPolicy: IfNotPresent</code>: dùng image đã tải sẵn trên node, không kéo lại từ Internet.'
],
[
'<code>kubectl rollout status deploy/web --timeout=120s</code>: theo dõi tiến trình triển khai của Deployment <code>web</code> cho tới khi đủ 4 Pod đều sẵn sàng.',
'<code>kubectl get pods -l app=web -o wide</code>: lọc các Pod mang nhãn <code>app=web</code> và hiện thêm cột <code>NODE</code> để xác nhận Pod đã rải sang cả 2 worker.'
]
],
[
[
'<code>kubectl create pdb web-budget</code>: tạo đối tượng <b>PodDisruptionBudget (PDB)</b> giúp bảo vệ ứng dụng khi bảo trì chủ động (như lúc chạy <code>drain</code>).',
'<code>--selector=app=web</code>: áp dụng ngân sách gián đoạn này cho các Pod có nhãn <code>app=web</code>.',
'<code>--min-available=3</code>: yêu cầu luôn giữ tối thiểu 3 Pod khỏe mạnh đang phục vụ — với 4 Pod thì chỉ được rút tối đa 1 Pod tại một thời điểm.'
],
[
'<code>kubectl get pdb web-budget</code>: xem nhanh bảng tóm tắt, chú ý cột <code>ALLOWED DISRUPTIONS</code> (số Pod được phép rút hiện tại).',
'<code>kubectl describe pdb web-budget</code>: xem chi tiết các thông số và sự kiện liên quan của PDB.'
]
],
[
[
'<code>kubectl cordon kadm-w1</code>: đánh dấu node <code>kadm-w1</code> là <code>SchedulingDisabled</code> — cấm Scheduler đặt thêm Pod mới lên máy này, nhưng <b>không đuổi</b> các Pod đang chạy.',
'<code>kubectl get nodes</code>: kiểm tra cột <code>STATUS</code> của <code>kadm-w1</code> đã đổi thành <code>Ready,SchedulingDisabled</code>.'
],
[
'<code>-l app=web</code>: lọc các Pod thuộc ứng dụng <code>web</code>.',
'<code>--field-selector spec.nodeName=kadm-w1</code>: bộ lọc theo trường nội bộ của Kubernetes — chỉ lấy các Pod đang nằm trên node <code>kadm-w1</code>.'
]
],
[
[
'<code>kubectl drain kadm-w1</code>: tự động cordon (nếu chưa) rồi gửi yêu cầu Eviction để rút êm toàn bộ Pod ứng dụng khỏi <code>kadm-w1</code> sang node khác.',
'<code>--ignore-daemonsets</code>: cờ bắt buộc khi drain vì các Pod DaemonSet (như mạng <code>kindnet</code>, <code>kube-proxy</code>) luôn gắn cố định với từng node và không thể di chuyển đi nơi khác.',
'<code>--timeout=180s</code>: giới hạn tối đa 180 giây chờ PDB cho phép rút dần từng Pod.'
],
[
'<code>kubectl rollout status deploy/web</code>: đảm bảo đủ 4 Pod ứng dụng vẫn đang chạy ổn định.',
'<code>kubectl get pods -A -o wide --field-selector spec.nodeName=kadm-w1</code>: cờ <code>-A</code> (<code>--all-namespaces</code>) xem mọi Pod ở tất cả namespace còn lại trên <code>kadm-w1</code> — chỉ nên còn các Pod DaemonSet hệ thống.',
'<code>kubectl get pods -l app=web -o wide</code>: xác nhận cả 4 Pod <code>web</code> đã chuyển sang <code>kadm-w2</code>.'
]
],
[
[
'<code>systemctl restart kubelet</code>: khởi động lại dịch vụ <code>kubelet</code> ngay trên máy worker <code>kadm-w1</code> (mô phỏng thao tác bảo trì/nâng cấp dịch vụ).',
'<code>systemctl is-active kubelet</code>: kiểm tra <code>kubelet</code> đã chạy lại (<code>active</code>) chưa.',
'<code>journalctl -u kubelet -n 6 --no-pager</code>: <code>journalctl</code> đọc nhật ký hệ thống (systemd logs); <code>-u kubelet</code> lọc riêng dịch vụ kubelet; <code>-n 6</code> chỉ lấy 6 dòng mới nhất; <code>--no-pager</code> in thẳng ra màn hình không mở trình duyệt trang <code>less</code>.'
],
[
'<code>kubectl wait --for=condition=Ready node/kadm-w1</code>: chờ <code>kadm-w1</code> báo trạng thái <code>Ready</code> về API server sau khi restart kubelet.',
'<code>kubectl uncordon kadm-w1</code>: gỡ trạng thái <code>SchedulingDisabled</code>, cho phép Scheduler đặt Pod mới lên <code>kadm-w1</code> trở lại.'
],
[
'<code>kubectl rollout restart deployment/web</code>: kích hoạt thay thế lần lượt các Pod của <code>web</code> để Scheduler phân bổ lại Pod đều sang cả <code>kadm-w1</code> và <code>kadm-w2</code> (vì <code>uncordon</code> không tự kéo Pod cũ quay lại).',
'<code>kubectl rollout status</code> & <code>get pod -l app=web -o wide</code>: chờ thay xong và kiểm tra lại cột <code>NODE</code>.'
]
],
[
[
'<code>kubectl taint node kadm-w2 dedicated=labs:NoSchedule</code>: gắn <b>Taint</b> (nhãn "xua đuổi") lên node <code>kadm-w2</code> với khóa <code>dedicated</code>, giá trị <code>labs</code> và hiệu ứng <code>NoSchedule</code> (Pod mới không có <code>toleration</code> khớp sẽ bị chặn không cho vào node này).',
'<code>--overwrite</code>: ghi đè nếu taint cùng khóa đã tồn tại.'
],
[
'<code>nodeSelector: pool: green</code>: yêu cầu Pod <code>reserved</code> <b>phải</b> chọn node có nhãn <code>pool=green</code>.',
'<code>tolerations</code> với <code>operator: Equal</code>: khai báo Pod này "chịu được" đúng taint <code>dedicated=labs:NoSchedule</code> để vượt qua hàng rào của <code>kadm-w2</code>.',
'<code>command: ["sleep", "86400"]</code>: giữ container <code>busybox</code> sống suốt 24 giờ (86.400 giây) thay vì thoát ngay lập tức.'
],
[
'<code>kubectl wait --for=condition=Ready pod/reserved</code>: đợi Pod khởi động xong.',
'<code>kubectl get pod reserved -o wide</code>: xem cột <code>NODE</code> để xác nhận <code>reserved</code> đã được đặt chính xác vào <code>kadm-w2</code>.'
]
],
[
[
'<code>kubectl taint node kadm-w2 dedicated=labs:NoSchedule-</code>: dấu trừ <code>-</code> ở cuối cùng là cú pháp chuẩn của <code>kubectl</code> để <b>gỡ bỏ</b> taint đó khỏi node.',
'<code>kubectl expose deploy web --name=web-internal --port=80 --target-port=80</code>: tạo Service nội bộ tên <code>web-internal</code> trỏ vào Deployment <code>web</code> (<code>--port</code> là cổng của Service, <code>--target-port</code> là cổng Nginx lắng nghe bên trong Pod).'
],
[
'<code>kubectl exec reserved -- ...</code>: chạy lệnh bên trong container của Pod <code>reserved</code>; dấu <code>--</code> tách tham số của <code>kubectl</code> với lệnh chạy trong Pod.',
'<code>wget -T 5 -qO- http://web-internal</code>: <code>wget</code> là công cụ tải nội dung web bằng dòng lệnh; <code>-T 5</code> đặt timeout 5 giây; <code>-q</code> (quiet) ẩn log tiến trình; <code>-O-</code> in thẳng HTML tải được ra màn hình (thay vì lưu thành tệp).',
'<code>| head</code>: dấu ống <code>|</code> (pipe) truyền kết quả lệnh trước sang lệnh <code>head</code>, lệnh <code>head</code> chỉ giữ lại 10 dòng đầu tiên cho gọn màn hình.'
],
[
'<code>ip=$(...)</code>: cú pháp <b>Command Substitution</b> trong Bash — chạy lệnh bên trong <code>$(...)</code> trước rồi gán kết quả đầu ra vào biến tên <code>ip</code>.',
'<code>-o jsonpath=\'{.items[0].status.podIP}\'</code>: trích xuất đúng trường địa chỉ IP của Pod đầu tiên (<code>[0]</code>) nằm trên <code>kadm-w1</code>.',
'<code>echo "$ip"</code>: in giá trị biến <code>ip</code> ra màn hình (dấu <code>$</code> dùng để đọc giá trị biến).',
'<code>wget -T 5 -qO- "http://$ip" | head</code>: gọi HTTP trực tiếp tới IP của Pod ở worker 1 từ Pod <code>reserved</code> ở worker 2 để kiểm chứng mạng liên node thông suốt.'
]
]
],
k:[
[
[
'<code>kubectl</code>: chương trình dòng lệnh chính dùng để ra lệnh cho cụm Kubernetes.',
'<code>version --client</code>: xem phiên bản của riêng chương trình <code>kubectl</code> cài trên máy bạn. Cờ <code>--client</code> <b>không</b> gửi yêu cầu lên cụm (chỉ chứng minh terminal tìm thấy <code>kubectl</code>).'
],
[
'<code>kubectl config current-context</code>: xem <b>context</b> hiện tại — mỗi context giống như một hồ sơ kết nối gồm: cụm nào, tài khoản nào và namespace mặc định nào.',
'<code>kubectl config view --minify</code>: xem cấu hình kubeconfig nhưng cờ <code>--minify</code> chỉ giữ lại đúng phần của context đang dùng cho gọn.',
'<code>-o jsonpath=\'{..namespace}{"\\n"}\'</code>: <code>-o</code> (output) chọn định dạng đầu ra là <b>JSONPath</b> (công cụ trích xuất dữ liệu theo đường dẫn trường); <code>..namespace</code> tìm trường <code>namespace</code> ở mọi cấp lồng nhau, còn <code>{"\\n"}</code> in thêm dấu xuống dòng.'
],
[
'<code>kubectl get nodes</code>: hỏi API server danh sách các máy (node) trong cụm.',
'<code>-o wide</code>: hiển thị thêm các cột chi tiết (như <code>INTERNAL-IP</code>, hệ điều hành, <code>CONTAINER-RUNTIME</code>) thay vì bảng rút gọn mặc định.'
],
[
'<code>--no-headers</code>: bỏ dòng tiêu đề (<code>NAME STATUS ROLES...</code>) ở đầu bảng để chỉ còn dữ liệu thuần.',
'<code>|</code> (dấu ống / <b>pipe</b> trong Linux): nối hai lệnh với nhau — lấy toàn bộ chữ in ra của lệnh bên trái làm đầu vào cho lệnh bên phải.',
'<code>awk \'{print $1, $2}\'</code>: <b><code>awk</code></b> là công cụ xử lý văn bản theo từng cột cực mạnh trên Linux. Mặc định <code>awk</code> tự tách mỗi dòng theo khoảng trắng thành các cột <code>$1</code> (cột 1 = tên node), <code>$2</code> (cột 2 = trạng thái <code>Ready</code>)... nên <code>{print $1, $2}</code> chỉ in ra 2 cột đầu.',
'<code>tee node.txt</code>: <b><code>tee</code></b> giống như ống chữ T — nhận dữ liệu đi vào rồi chia làm 2 nhánh: <b>vừa in ra màn hình</b> cho bạn xem, <b>vừa ghi đè vào tệp <code>node.txt</code></b> cùng lúc.'
]
],
[
[
'<code>kubectl auth can-i &lt;hành-động&gt; &lt;tài-nguyên&gt;</code>: hỏi hệ thống phân quyền RBAC xem tài khoản hiện tại có được phép làm thao tác đó không (chỉ hỏi <code>yes/no</code>, không tạo hay xóa thật).',
'<code>||</code> (OR trong Bash): nếu lệnh bên trái thất bại (trả mã thoát khác 0 — ở đây <code>can-i</code> trả về <code>no</code> với mã thoát = <code>1</code>) thì chạy lệnh bên phải.',
'<code>test $? -eq 1</code>: biến đặc biệt <code>$?</code> chứa <b>mã thoát (exit code)</b> của lệnh vừa chạy ngay trước đó; <code>test ... -eq 1</code> kiểm tra mã thoát có đúng bằng 1 không để cả dòng kết thúc sạch đẹp.'
],
[
'<code>kubectl get node cka-control -o jsonpath=\'{.status.nodeInfo.containerRuntimeVersion}\'</code>: đọc đúng trường phiên bản runtime (ví dụ <code>containerd://...</code>) trong dữ liệu JSON của node <code>cka-control</code>.',
'<code>| tee runtime.txt</code>: vừa hiện kết quả trên màn hình vừa lưu vào tệp <code>runtime.txt</code>.',
'<code>; echo</code>: dấu <code>;</code> tách lệnh tiếp theo; <code>echo</code> (không kèm chữ) chỉ in một dòng trống để dấu nhắc terminal không bị dính sát vào chuỗi vừa in.'
]
],
[
[
'<code>kubectl run hello</code>: lệnh tạo nhanh (imperative) một <b>Pod đơn lẻ</b> tên là <code>hello</code> (không có Deployment quản lý nên nếu xóa sẽ không tự sinh lại).',
'<code>--image=nginx:alpine</code>: chỉ định container image dùng để chạy (Nginx bản siêu nhẹ Alpine Linux).',
'<code>--port=80</code>: ghi chú khai báo container lắng nghe cổng 80.'
],
[
'<code>kubectl wait --for=condition=Ready pod/hello --timeout=90s</code>: dừng chờ cho tới khi Pod <code>hello</code> đạt điều kiện <code>Ready</code> (sẵn sàng phục vụ), quá 90 giây sẽ báo hết giờ.',
'<code>kubectl get pod hello -o wide</code>: xem cột <code>READY</code> (<code>1/1</code>), <code>STATUS</code> (<code>Running</code>), IP và tên Node đang chạy Pod.'
],
[
'<code>kubectl exec hello -- ...</code>: mở thực thi một lệnh trực tiếp <b>bên trong container</b> của Pod <code>hello</code>. Dấu <code>--</code> ngăn cách cờ của <code>kubectl</code> với lệnh sẽ chạy trong Pod.',
'<code>wget -qO- http://127.0.0.1</code>: <code>wget</code> gửi yêu cầu HTTP tới <code>127.0.0.1</code> (chính là máy chủ Nginx trong Pod); cờ <code>-q</code> ẩn thông báo tải, <code>-O-</code> in thẳng mã HTML ra màn hình thay vì lưu tệp.',
'<code>| head</code>: truyền kết quả qua ống <code>|</code> sang lệnh <code>head</code> để chỉ in 10 dòng đầu tiên của trang HTML.'
]
],
[
[
'<code>kubectl explain pod.spec.containers</code>: tra cứu tài liệu chính thức về cấu trúc trường YAML ngay trong terminal (cực kỳ hữu ích khi đi thi CKA mà quên tên trường!).',
'<code>| head -20</code>: chỉ lấy <b>20 dòng đầu tiên</b> (<code>-20</code>) của tài liệu để đỡ trôi màn hình.'
],
[
'<code>cat > blue.yaml <<\'EOF\' ... EOF</code>: tạo mới (hoặc ghi đè nhờ dấu <code>></code>) tệp <code>blue.yaml</code> bằng toàn bộ đoạn YAML nằm giữa 2 mốc <code>EOF</code> (Here-Document). Dấu nháy đơn <code>\'EOF\'</code> giữ nguyên chữ, không để Bash hiểu nhầm ký tự đặc biệt.',
'<code>apiVersion</code> / <code>kind</code>: chọn nhóm API (<code>v1</code>) và loại tài nguyên (<code>Pod</code>).',
'<code>metadata.name</code> & <code>metadata.labels</code>: đặt tên Pod là <code>blue</code> và gắn nhãn <code>track: blue</code> để tìm kiếm/nhóm sau này.',
'<code>spec.containers</code>: danh sách container (bắt đầu bằng dấu gạch ngang <code>-</code>), thụt lề bắt buộc dùng dấu cách (space), không dùng phím Tab.'
],
[
'<code>kubectl apply --dry-run=server -f blue.yaml</code>: gửi tệp (<code>-f</code> = filename) lên API server để kiểm tra lỗi cú pháp/quyền (<code>--dry-run=server</code>) nhưng <b>chưa lưu thật</b> vào cụm.',
'<code>kubectl apply -f blue.yaml</code>: áp dụng thật tệp YAML để tạo hoặc cập nhật Pod.',
'<code>kubectl get pods -l track=blue</code>: lọc (<code>-l</code> = label selector) chỉ hiển thị các Pod có nhãn <code>track=blue</code>.'
]
],
[
[
'<code>kubectl create deployment shop --image=nginx:alpine</code>: tạo nhanh một <b>Deployment</b> tên <code>shop</code> (Deployment tự tạo ReplicaSet, rồi ReplicaSet tạo Pod và luôn giữ đúng số lượng bản sao).',
'<code>kubectl rollout status deployment/shop --timeout=90s</code>: chờ và theo dõi tiến độ triển khai cho tới khi Pod đã sẵn sàng 100%.'
],
[
'<code>kubectl scale deployment shop --replicas=2</code>: điều chỉnh số bản sao mong muốn của Deployment <code>shop</code> lên 2 Pod.',
'<code>kubectl get deployment,rs,pod -l app=shop</code>: có thể liệt kê nhiều loại tài nguyên cùng lúc bằng dấu phẩy (<code>rs</code> = viết tắt của <code>replicaset</code>), lọc theo nhãn <code>app=shop</code> mà Deployment tự gắn.'
],
[
'<code>$(kubectl get pods -l app=shop -o jsonpath=\'{.items[0].metadata.name}\')</code>: cú pháp <code>$(...)</code> trong Bash chạy lệnh con bên trong để lấy tên của Pod đầu tiên (<code>.items[0]</code>), rồi nhét tên đó vào lệnh <code>kubectl delete pod ...</code> bên ngoài.',
'<code>--wait=false</code>: trả quyền điều khiển terminal lại ngay lập tức thay vì đợi Pod cũ xóa xong hẳn.',
'<code>rollout status</code> & <code>get pods</code>: quan sát Deployment tự phát hiện thiếu Pod và lập tức tạo Pod mới mang tên khác thay thế.'
]
],
[
[
'<code>kubectl get pods -l app=shop --show-labels</code>: cờ <code>--show-labels</code> hiện thêm cột <code>LABELS</code> ở cuối bảng để bạn thấy rõ nhãn <code>app=shop</code> mà Service sẽ dựa vào để tìm Pod.'
],
[
'<code>kubectl expose deployment shop --name=store</code>: tạo nhanh một <b>Service</b> tên <code>store</code> và tự động copy bộ chọn nhãn (selector) từ Deployment <code>shop</code>.',
'<code>--port=8080</code>: cổng mà các máy khách bên trong cụm sẽ gọi vào Service <code>store</code>.',
'<code>--target-port=80</code>: cổng thật mà ứng dụng Nginx bên trong mỗi Pod đang lắng nghe (Service sẽ chuyển tiếp <code>8080 → 80</code>).'
],
[
'<code>kubectl get svc store</code>: <code>svc</code> là viết tắt của <code>service</code>, xem ClusterIP và ánh xạ cổng của <code>store</code>.',
'<code>kubectl get endpointslice -l kubernetes.io/service-name=store</code>: <b>EndpointSlice</b> lưu danh sách địa chỉ IP thật của các Pod đang Ready mà Service <code>store</code> sẽ gửi lưu lượng tới.'
]
],
[
[
'<code>kubectl get nodes -L kubernetes.io/os</code>: cờ <code>-L</code> (in hoa) thêm cột hiển thị giá trị nhãn <code>kubernetes.io/os</code> (nhãn hệ điều hành có sẵn của Kubernetes, ví dụ <code>linux</code>) cho từng node.'
],
[
'<code>kubectl apply -f - <<\'EOF\' ... EOF</code>: gửi thẳng đoạn YAML vào <code>kubectl apply</code> mà không cần lưu thành tệp trung gian (<code>-f -</code> nghĩa là đọc từ bàn phím/luồng đầu vào).',
'<code>nodeSelector</code>: ràng buộc bắt buộc Scheduler chỉ được chọn những node có nhãn khớp <code>kubernetes.io/os: linux</code>.',
'<code>resources.requests.cpu: 50m</code>: mức CPU tối thiểu đặt chỗ để Scheduler xét xem node có đủ chỗ không (<code>1000m</code> = 1 CPU, nên <code>50m</code> = 5% của 1 nhân CPU).',
'<code>resources.limits.cpu: 200m</code>: trần CPU tối đa container được phép dùng khi chạy (vượt quá sẽ bị bóp hiệu năng).'
],
[
'<code>kubectl wait pod/tiny --for=condition=Ready</code>: chờ Pod <code>tiny</code> khởi chạy thành công.',
'<code>kubectl describe pod tiny | tail -20</code>: <code>describe</code> in toàn bộ thông tin chi tiết & lịch sử sự kiện (<code>Events</code>) của Pod; ống <code>|</code> nối sang lệnh <b><code>tail -20</code></b> của Linux — ngược với <code>head</code>, <code>tail -20</code> chỉ lấy <b>20 dòng cuối cùng</b> (chính là mục <code>Events</code>).'
]
],
[
[
'<code>kubectl run logger --image=busybox:1.37</code>: chạy một Pod bằng <code>busybox</code> (image Linux siêu nhỏ có sẵn các lệnh shell cơ bản).',
'<code>--restart=Never</code>: không tự khởi động lại khi tiến trình chạy xong (phù hợp cho tác vụ chạy 1 lần rồi kết thúc với trạng thái <code>Completed</code>).',
'<code>-- sh -c \'echo order-42-ok; sleep 2\'</code>: chạy trình thông dịch shell <code>sh</code> với cờ <code>-c</code> (command string) để thực thi chuỗi lệnh: <code>echo</code> in chữ <code>order-42-ok</code> rồi <code>sleep 2</code> ngủ 2 giây trước khi thoát.'
],
[
'<code>kubectl wait --for=jsonpath=\'{.status.phase}\'=Succeeded pod/logger</code>: chờ cho đến khi trường <code>status.phase</code> của Pod chuyển sang <code>Succeeded</code> (chạy xong không lỗi).',
'<code>kubectl logs logger | tee logger.txt</code>: <code>kubectl logs</code> lấy nội dung mà ứng dụng in ra màn hình chuẩn (stdout/stderr); <code>| tee logger.txt</code> vừa in ra màn hình vừa ghi vào tệp <code>logger.txt</code>.'
],
[
'<code>kubectl describe pod logger | tail -15</code>: xem 15 dòng cuối của <code>describe</code> để phân biệt: <b>Events</b> là nhật ký của Kubernetes (lập lịch, kéo image, khởi chạy), còn <b>logs</b> là chữ do chính ứng dụng in ra.'
]
],
[
[
'<code>kubectl create configmap settings --from-literal=MODE=training</code>: tạo <b>ConfigMap</b> (kho lưu cấu hình dạng khóa=giá trị không nhạy cảm); cờ <code>--from-literal</code> truyền trực tiếp cặp <code>KEY=VALUE</code> ngay trên dòng lệnh thay vì đọc từ tệp.'
],
[
'<code>envFrom</code> + <code>configMapRef.name: settings</code>: nạp <b>toàn bộ</b> các cặp khóa–giá trị trong ConfigMap <code>settings</code> thành biến môi trường (environment variables) bên trong container lúc khởi động.'
],
[
'<code>kubectl exec config-demo -- printenv MODE</code>: chạy lệnh <code>printenv</code> của Linux bên trong Pod <code>config-demo</code> để in giá trị biến môi trường <code>MODE</code> (cần ra chữ <code>training</code>). Lưu ý: nếu sửa ConfigMap sau này, biến môi trường của container đang chạy không tự đổi.'
]
],
[
[
'<code>kubectl create deployment release --image=nginx:alpine</code>: tạo Deployment ban đầu (đây là <b>revision 1</b>).',
'<code>kubectl rollout status deploy/release</code>: <code>deploy</code> là viết tắt của <code>deployment</code>; chờ bản đầu tiên chạy ổn định hoàn toàn.'
],
[
'<code>kubectl set env deploy/release COLOR=green</code>: thêm biến môi trường <code>COLOR=green</code> vào mẫu Pod (<code>spec.template</code>) của Deployment — mọi thay đổi ở <code>spec.template</code> đều tạo ra bản phát hành mới (<b>revision 2</b>) và tự rolling update.',
'<code>kubectl rollout history deploy/release</code>: xem danh sách lịch sử các revision đã triển khai.'
],
[
'<code>kubectl rollout undo deploy/release</code>: hoàn tác (rollback) về mẫu Pod của phiên bản trước đó (Kubernetes sẽ tạo thành <b>revision 3</b> với nội dung của revision 1, biến <code>COLOR</code> biến mất).'
]
],
[
[
'<code>kubectl create cm recovery --from-literal=stage=stable</code>: <code>cm</code> là viết tắt của <code>configmap</code>.',
'<code>--dry-run=client -o yaml</code>: kết hợp "thần thánh" khi thi CKA! <code>--dry-run=client</code> bảo <code>kubectl</code> chỉ dựng bản YAML ở phía máy bạn mà <b>chưa gửi lên server</b>, còn <code>-o yaml</code> in bản YAML sạch (không dính UID hay timestamp cũ) ra màn hình.',
'<code>> backup.yaml</code>: dấu <code>></code> (redirect output) trong Linux chuyển toàn bộ đầu ra YAML đó ghi đè vào tệp <code>backup.yaml</code> thay vì in ra màn hình.',
'<code>kubectl apply -f backup.yaml</code>: áp dụng tệp <code>backup.yaml</code> để tạo ConfigMap thật trên cụm.'
],
[
'<code>kubectl patch cm recovery -p \'{"data":{"stage":"broken"}}\'</code>: lệnh <code>patch</code> sửa nhanh <b>một phần nhỏ</b> trường dữ liệu (JSON) của đối tượng đang chạy trên cụm mà không cần mở tệp YAML.',
'<code>kubectl get cm recovery -o yaml</code>: in toàn bộ YAML hiện tại từ cụm để xác nhận <code>stage</code> đã bị đổi thành <code>broken</code>.'
],
[
'<code>kubectl apply -f backup.yaml</code>: áp dụng lại tệp sao lưu gốc để khôi phục <code>stage</code> về <code>stable</code>.',
'<code>-o jsonpath=\'{.data.stage}\'; echo</code>: đọc thẳng giá trị <code>data.stage</code> trên API server để kiểm chứng, kèm <code>echo</code> xuống dòng.'
]
],
[
[
'<code>kubectl create serviceaccount reader</code>: tạo một <b>ServiceAccount</b> (tài khoản danh tính dành cho Pod/ứng dụng khi gọi Kubernetes API, khác với tài khoản người dùng).'
],
[
'<code>kubectl create role read-pods</code>: tạo một <b>Role</b> (bộ quy tắc quyền giới hạn trong 1 namespace).',
'<code>--verb=get,list,watch</code>: chỉ cho phép các hành động đọc (<code>get</code>: xem 1 cái, <code>list</code>: liệt kê, <code>watch</code>: theo dõi thay đổi — không được <code>create</code> hay <code>delete</code>).',
'<code>--resource=pods</code>: giới hạn các hành động đó chỉ áp dụng lên tài nguyên <code>pods</code>.'
],
[
'<code>ns=$(kubectl config view --minify -o jsonpath=\'{..namespace}\')</code>: lưu tên namespace hiện tại vào biến Bash <code>ns</code>.',
'<code>kubectl create rolebinding reader-access --role=read-pods --serviceaccount=$ns:reader</code>: <b>RoleBinding</b> là cầu nối gắn <code>Role</code> vào <code>ServiceAccount</code> (cú pháp <code>&lt;namespace&gt;:&lt;tên-sa&gt;</code>, dùng biến <code>$ns</code> vừa lấy).',
'<code>kubectl describe rolebinding reader-access</code>: kiểm tra lại mục <code>Role</code> và <code>Subjects</code> xem đã nối đúng chưa.'
]
],
[
[
'<code>kubectl get networkpolicy</code>: liệt kê các chính sách tường lửa mạng (NetworkPolicy) hiện có trong namespace (nếu chưa có sẽ báo <code>No resources found</code>).'
],
[
'<code>kind: NetworkPolicy</code>: tài nguyên khai báo luật tường lửa cho Pod (lưu lượng đi vào <code>Ingress</code> / đi ra <code>Egress</code>).',
'<code>podSelector.matchLabels: app: vault</code>: chính sách này chỉ áp lên các Pod mang nhãn <code>app=vault</code>.',
'<code>policyTypes: [Ingress]</code> kèm <code>ingress: []</code> (danh sách rỗng): chặn <b>toàn bộ</b> kết nối đi vào các Pod <code>app=vault</code> (mặc định từ chối hết khi có NetworkPolicy chọn tới).'
],
[
'<code>kubectl describe networkpolicy isolate-vault</code>: xem bản diễn giải dễ đọc của chính sách (kiểm tra <code>PodSelector</code> và mục <code>Allowing ingress traffic: &lt;none&gt;</code>).'
]
],
[
[
'<code>kubectl get storageclass</code>: liệt kê các lớp lưu trữ (StorageClass) có sẵn trong cụm. Chú ý cột <code>PROVISIONER</code> (bộ cấp ổ) và <code>VOLUMEBINDINGMODE</code> (chế độ <code>WaitForFirstConsumer</code> nghĩa là đợi đến khi có Pod gắn ổ mới bắt đầu cấp phát thật).'
],
[
'<code>kind: PersistentVolumeClaim</code> (PVC): phiếu yêu cầu cấp dung lượng lưu trữ.',
'<code>storageClassName: local-path</code>, <code>accessModes: [ReadWriteOnce]</code> (gắn đọc/ghi trên 1 node), <code>resources.requests.storage: 128Mi</code> (xin 128 MiB dung lượng).',
'<code>kubectl get pvc</code>: xem trạng thái PVC (ban đầu ở <code>Pending</code> là bình thường nếu StorageClass dùng <code>WaitForFirstConsumer</code>).'
],
[
'<code>spec.volumes</code> + <code>persistentVolumeClaim.claimName: cache-data</code>: khai báo gắn PVC <code>cache-data</code> thành một ổ đĩa tên nội bộ là <code>data</code> cho Pod.',
'<code>volumeMounts</code> (<code>name: data</code>, <code>mountPath: /cache</code>): gắn ổ đĩa <code>data</code> đó vào đường dẫn thư mục <code>/cache</code> bên trong container Nginx.',
'<code>kubectl wait</code> & <code>kubectl get pvc</code>: đợi Pod Ready rồi kiểm tra PVC đã chuyển sang trạng thái <code>Bound</code> (đã cấp ổ thành công).'
],
[
'<code>kubectl exec cache -- sh -c \'echo saved > /cache/test && cat /cache/test\'</code>: chạy lệnh shell bên trong Pod <code>cache</code> — <code>echo saved > /cache/test</code> tạo tệp <code>/cache/test</code> chứa chữ <code>saved</code>, rồi sau dấu <code>&&</code> lệnh <code>cat /cache/test</code> đọc lại nội dung tệp đó để chứng minh ghi/đọc ổ PVC thành công.'
]
],
[
[
'<code>kubectl get svc store</code>: kiểm tra Service <code>store</code> (tạo từ bài 06) vẫn còn tồn tại và đang mở cổng <code>8080</code>.'
],
[
'<code>kubectl run client --image=busybox:1.37 -- sleep 14400</code>: tạo Pod <code>client</code> chạy lệnh <code>sleep 14400</code> (ngủ 4 tiếng) để giữ Pod sống làm máy trạm kiểm tra mạng bên trong cụm.',
'<code>kubectl wait pod/client --for=condition=Ready</code>: đợi Pod <code>client</code> sẵn sàng.'
],
[
'<code>ns=$(...)</code>: lấy tên namespace hiện tại vào biến <code>ns</code>.',
'<code>kubectl exec client -- nslookup store.$ns.svc.cluster.local</code>: <b><code>nslookup</code></b> là công cụ tra cứu DNS — kiểm tra CoreDNS của cụm có phân giải tên đầy đủ (FQDN: <code>&lt;service&gt;.&lt;namespace&gt;.svc.cluster.local</code>) ra đúng ClusterIP của <code>store</code> không.',
'<code>kubectl exec client -- wget -qO- http://store:8080 | tee response.txt | head</code>: gọi HTTP từ Pod <code>client</code> tới Service <code>store</code> cổng <code>8080</code>, dùng <code>tee</code> lưu toàn bộ HTML về tệp <code>response.txt</code> trên máy terminal học, rồi dùng <code>head</code> chỉ in 10 dòng đầu ra màn hình.'
]
],
[
[
'<code>kubectl create ingress store-edge</code>: tạo nhanh tài nguyên <b>Ingress</b> (bộ định tuyến HTTP/HTTPS theo tên miền và đường dẫn URL).',
'<code>--rule="store.test/shop*=store:8080"</code>: quy tắc gồm 2 vế cách nhau bởi dấu <code>=</code> — vế trái là tên miền <code>store.test</code> + đường dẫn tiền tố <code>/shop</code> (dấu <code>*</code> báo hiệu kiểu <code>Prefix</code>), vế phải là tên Service đích <code>store</code> và cổng <code>8080</code>.'
],
[
'<code>kubectl describe ingress store-edge</code>: kiểm tra chi tiết bảng <code>Rules</code> (Host, Path, Backends) để chắc chắn khớp yêu cầu.'
]
],
[
[
'<code>kubectl get nodes -o wide</code>: xem tổng quan node hiện tại (địa chỉ IP, runtime).',
'<code>kubectl get node cka-control -o jsonpath=\'{.status.nodeInfo.kubeletVersion}\'; echo</code>: trích xuất riêng phiên bản <code>kubelet</code> đang chạy trên node (khác với phiên bản <code>kubectl</code> phía client).'
],
[
'<code>printf \'%s\\n\' \'dòng 1\' \'dòng 2\' ...</code>: lệnh <b><code>printf</code></b> của Linux in dữ liệu theo định dạng chuẩn — <code>\'%s\\n\'</code> nghĩa là in từng chuỗi tham số phía sau trên <b>một dòng riêng biệt</b> (rất gọn khi cần ghi nhiều dòng vào tệp).',
'<code>| tee plan.txt</code>: vừa hiển thị danh sách 6 bước dựng cụm kubeadm ra màn hình, vừa ghi vào tệp <code>plan.txt</code>.'
],
[
'<code>cat -n plan.txt</code>: đọc nội dung tệp <code>plan.txt</code> kèm cờ <code>-n</code> (number) để <b>tự động đánh số thứ tự từng dòng</b> (1, 2, 3...).'
]
],
[
[
'<code>mkdir -p tinychart/templates</code>: tạo cấu trúc thư mục cho một <b>Helm Chart</b> (thư mục gốc <code>tinychart</code> và thư mục con <code>templates</code> chứa mẫu YAML).',
'<code>cat > tinychart/Chart.yaml <<\'EOF\' ... EOF</code>: tạo tệp khai báo thông tin gói Chart (<code>apiVersion: v2</code>, tên, phiên bản).',
'<code>echo \'color: blue\' > tinychart/values.yaml</code>: tạo tệp <code>values.yaml</code> chứa giá trị biến mặc định (<code>color: blue</code>).'
],
[
'<code>{{ .Release.Name }}</code> và <code>{{ .Values.color | quote }}</code>: cú pháp mẫu (Go template) của <b>Helm</b> — tự điền tên bản cài đặt (release) và giá trị <code>color</code> từ <code>values.yaml</code>; <code>| quote</code> bọc giá trị trong dấu ngoặc kép cho chuẩn chuỗi YAML.',
'<code>helm template sample ./tinychart</code>: lệnh dựng thử (render) template ra màn hình YAML hoàn chỉnh với tên release là <code>sample</code> để kiểm tra trước mà <b>chưa cài lên cụm</b>.'
],
[
'<code>helm upgrade --install sample ./tinychart --set color=green</code>: cài đặt chart <code>./tinychart</code> thành release tên <code>sample</code>; kết hợp <code>upgrade --install</code> vừa cài mới nếu chưa có, vừa nâng cấp nếu đã có; cờ <code>--set color=green</code> ghi đè giá trị mặc định <code>blue</code> thành <code>green</code>.',
'<code>helm list</code>: xem danh sách các Helm release đã cài trong namespace hiện tại.',
'<code>kubectl get cm sample-color -o yaml</code>: kiểm tra ConfigMap thật được Helm tạo ra trên cụm.'
]
],
[
[
'<code>mkdir -p overlay</code> & <code>cat > overlay/kustomization.yaml <<\'EOF\' ... EOF</code>: tạo tệp điều phối của <b>Kustomize</b> (công cụ tùy biến YAML tích hợp sẵn trong <code>kubectl</code>, không cần viết template).',
'<code>namePrefix: dev-</code>: tự động gắn tiền tố <code>dev-</code> vào đầu tên mọi tài nguyên sinh ra.',
'<code>configMapGenerator</code>: tự sinh ConfigMap tên <code>feature</code> với cặp dữ liệu <code>REGION=asia</code>.',
'<code>disableNameSuffixHash: true</code>: tắt chuỗi ký tự băm ngẫu nhiên ở cuối tên ConfigMap (mặc định Kustomize thêm mã hash để tự kích hoạt rollout khi dữ liệu đổi).'
],
[
'<code>kubectl kustomize overlay</code>: xem trước bản YAML kết quả mà Kustomize dựng từ thư mục <code>overlay</code> (chưa gửi lên cụm).',
'<code>kubectl apply -k overlay</code>: cờ <code>-k</code> (kustomize) thay cho <code>-f</code> — yêu cầu <code>kubectl</code> tự dựng YAML từ thư mục Kustomize rồi áp dụng thẳng lên cụm.',
'<code>kubectl get cm dev-feature -o yaml</code>: xác nhận ConfigMap <code>dev-feature</code> đã có trên cụm.'
]
],
[
[
'Tạo Service tên <code>faulty</code> có chủ ý gắn sai nhãn <code>selector.app: old-shop</code> (trong khi các Pod của Deployment <code>shop</code> lại mang nhãn <code>app: shop</code>) để mô phỏng sự cố thực tế.'
],
[
'<code>kubectl describe svc faulty</code>: xem mục <code>Selector</code> (<code>app=old-shop</code>) và mục <code>Endpoints</code> (đang bị trống <code>&lt;none&gt;</code>).',
'<code>kubectl get pods --show-labels</code>: đối chiếu nhãn thật trên Pod (<code>app=shop</code>) để phát hiện sự lệch nhau.',
'<code>kubectl get endpointslice -l kubernetes.io/service-name=faulty</code>: xác nhận không có IP Pod nào được gắn làm backend.'
],
[
'<code>kubectl patch svc faulty -p \'{"spec":{"selector":{"app":"shop"}}}\'</code>: dùng lệnh <code>patch</code> sửa nhanh đúng trường <code>spec.selector.app</code> thành <code>shop</code> mà không cần xóa Service tạo lại.',
'<code>kubectl describe svc faulty</code>: kiểm tra lại mục <code>Endpoints</code> đã xuất hiện IP của các Pod <code>shop</code>.'
]
],
[
[
'<code>kubectl get nodes -o json</code>: xuất toàn bộ dữ liệu của các node dưới định dạng <b>JSON</b>.',
'<code>| jq ".items[0].metadata.name"</code>: <b><code>jq</code></b> là công cụ đọc/lọc dữ liệu JSON trên Linux (rất tiện để dò cấu trúc trước khi viết <code>jsonpath</code>); <code>.items[0].metadata.name</code> đi vào mảng <code>items</code>, lấy phần tử đầu tiên (<code>[0]</code>), rồi lấy <code>metadata.name</code>.'
],
[
'<code>-o jsonpath=\'{range .items[*]}{.metadata.name}{"\\n"}{end}\'</code>: biểu thức vòng lặp trong <b>JSONPath</b> — <code>range .items[*]</code> duyệt qua <b>tất cả</b> (<code>*</code>) phần tử trong danh sách, với mỗi phần tử in ra <code>.metadata.name</code> kèm dấu xuống dòng <code>{"\\n"}</code>, rồi <code>{end}</code> kết thúc vòng lặp.',
'<code>> nodes.txt</code>: ghi đè toàn bộ kết quả (chỉ gồm tên node, không có tiêu đề cột) vào tệp <code>nodes.txt</code>.',
'<code>cat nodes.txt</code>: in lại nội dung tệp để kiểm tra chính xác trước khi nộp bài.'
]
],
[
[
'<code>kubectl create secret generic db-cred</code>: tạo Secret kiểu <code>generic</code> (Opaque) dùng lưu mật khẩu/khóa API.',
'<code>--from-literal=DB_USER=admin</code>: truyền trực tiếp cặp khóa–giá trị từ dòng lệnh (Kubernetes tự mã hóa sang Base64).',
'<code>-o jsonpath=\'{.data.DB_PASS}\' | base64 -d</code>: trích trường <code>data.DB_PASS</code> rồi đưa qua ống <code>|</code> sang lệnh <b><code>base64 -d</code></b> (decode) để giải mã về chữ gốc <code>cka2026</code>.'
],
[
'<code>valueFrom.secretKeyRef</code>: lấy riêng 1 khóa (<code>DB_USER</code>) từ Secret <code>db-cred</code> đưa vào biến môi trường của container.',
'<code>volumes[].secret.secretName: db-cred</code> + <code>volumeMounts</code> (<code>mountPath: /etc/secret</code>, <code>readOnly: true</code>): gắn toàn bộ khóa trong Secret thành các tệp chỉ đọc (<code>/etc/secret/DB_USER</code>, <code>/etc/secret/DB_PASS</code>).'
],
[
'<code>kubectl exec secret-app -- sh -c \'printenv DB_USER && cat /etc/secret/DB_PASS; echo\'</code>: chạy 2 lệnh kiểm tra bên trong Pod — <code>printenv</code> đọc biến môi trường, <code>cat</code> đọc tệp mật khẩu đã giải mã sẵn trong volume.'
]
],
[
[
'<code>kubectl create secret docker-registry regcred</code>: tạo Secret chuyên dụng kiểu <code>kubernetes.io/dockerconfigjson</code> để chứa thông tin đăng nhập kho container riêng (Private Registry).',
'<code>--docker-server</code>, <code>--docker-username</code>, <code>--docker-password</code>: khai báo địa chỉ registry và tài khoản kéo image.'
],
[
'<code>imagePullSecrets: [{name: regcred}]</code>: báo cho <code>kubelet</code> dùng Secret <code>regcred</code> khi kéo image của Pod này.',
'<code>spec.securityContext</code> (cấp Pod): <code>runAsUser: 1000</code> chạy tiến trình với UID 1000 (không chạy root UID 0); <code>fsGroup: 2000</code> gán nhóm sở hữu 2000 cho các volume gắn vào Pod.',
'<code>containers[].securityContext</code> (cấp Container): <code>allowPrivilegeEscalation: false</code> chặn leo thang đặc quyền; <code>capabilities.drop: ["ALL"]</code> tước sạch quyền hạt nhân Linux rồi chỉ cấp lại đúng <code>NET_BIND_SERVICE</code> (quyền mở cổng nhỏ hơn 1024).'
],
[
'<code>kubectl exec hardened -- id</code>: lệnh <b><code>id</code></b> của Linux in ra User ID (<code>uid=1000</code>), Group ID và các nhóm bổ sung (<code>groups=...2000</code>) của tiến trình đang chạy thật trong container.'
]
],
[
[
'<code>kubectl create serviceaccount cluster-auditor --dry-run=client -o yaml | kubectl apply -f -</code>: mẹo tạo idempotent — chạy nhiều lần không báo lỗi <code>AlreadyExists</code>.',
'<code>kubectl create clusterrole node-viewer --verb=get,list --resource=nodes,persistentvolumes</code>: tạo <b>ClusterRole</b> cấp quyền chỉ đọc cho tài nguyên cấp cụm (<code>nodes</code> và <code>persistentvolumes</code>).',
'<code>kubectl create clusterrolebinding node-viewer-bind ...</code>: gắn <code>ClusterRole</code> với ServiceAccount <code>cka-study:cluster-auditor</code> trên toàn cụm.'
],
[
'<code>kubectl auth can-i list nodes --as=system:serviceaccount:cka-study:cluster-auditor</code>: cờ <b><code>--as</code></b> giả lập danh tính một user hoặc ServiceAccount để kiểm tra chính xác quyền RBAC bạn vừa cấp (cực hữu ích để tự chấm bài khi thi CKA!).',
'<code>|| test $? -eq 1</code>: xác nhận lệnh thứ hai trả về <code>no</code> (mã thoát 1) — đảm bảo không cấp thừa quyền <code>delete</code>.'
],
[
'<code>--kubeconfig=custom.kubeconfig</code>: bảo <code>kubectl config</code> thao tác trên một tệp riêng tên <code>custom.kubeconfig</code> thay vì sửa tệp cấu hình chính <code>~/.kube/config</code>.',
'<code>set-cluster</code>, <code>set-credentials</code>, <code>set-context</code>, <code>use-context</code>: lần lượt khai báo cụm, tài khoản, ghép thành <code>audit-ctx</code> và kích hoạt làm context mặc định.',
'<code>kubectl config view --kubeconfig=custom.kubeconfig</code>: in toàn bộ tệp KubeConfig vừa dựng để kiểm tra.'
]
],
[
[
'<code>initContainers</code> thứ nhất (<code>prepare-html</code>): chạy trước container chính, dùng <code>echo ... > /work/index.html</code> ghi tệp web vào ổ chung <code>emptyDir</code> rồi kết thúc.',
'<code>initContainers</code> thứ hai (<code>log-agent</code>) có <code>restartPolicy: Always</code>: đây là cú pháp <b>Native Sidecar</b> chuẩn Kubernetes 1.28+ — khởi động trước app chính và tiếp tục chạy song song suốt vòng đời Pod.',
'<code>volumes[].emptyDir: {}</code>: tạo một thư mục tạm trống sống cùng vòng đời Pod để các container chia sẻ tệp với nhau (mount ở <code>/work</code> cho init/sidecar và <code>/usr/share/nginx/html</code> cho Nginx).'
],
[
'<code>kubectl logs web-sidecar -c log-agent</code>: cờ <b><code>-c</code></b> (container) chọn đúng container cần xem log trong Pod nhiều container.',
'<code>kubectl exec web-sidecar -c web -- wget -qO- http://127.0.0.1</code>: gọi thử máy chủ Nginx trong container <code>web</code> để xác nhận trang <code>&lt;h1&gt;CKA Ready&lt;/h1&gt;</code> do <code>prepare-html</code> tạo ra đang được phục vụ.'
]
],
[
[
'<code>kubectl create priorityclass high-app --value=100000</code>: tạo đối tượng <b>PriorityClass</b> cấp cụm có trọng số <code>100000</code> (mặc định <code>preemptionPolicy: PreemptLowerPriority</code> cho phép đẩy Pod ưu tiên thấp hơn nếu cụm hết chỗ).',
'<code>kubectl get priorityclasses</code>: xem danh sách PriorityClass kèm cột <code>VALUE</code> và <code>GLOBAL-DEFAULT</code>.'
],
[
'<code>kind: LimitRange</code>: chính sách đặt giá trị CPU/RAM mặc định (và trần min/max) cho từng container trong namespace.',
'<code>default</code>: mức <code>limits</code> tự gán nếu container không tự khai báo; <code>defaultRequest</code>: mức <code>requests</code> tự gán.'
],
[
'<code>priorityClassName: high-app</code>: gắn PriorityClass vào Pod (chú ý Pod này cố tình không khai báo <code>resources</code> để thấy <code>LimitRange</code> tự điền).',
'<code>-o jsonpath=\'{.spec.priority} {.spec.containers[0].resources}\'</code>: in cùng lúc điểm ưu tiên thực tế (<code>100000</code>) và khối <code>resources</code> mà Kubernetes đã tự chèn vào Pod.'
]
],
[
[
'Deployment <code>api-scale</code> khai báo rõ <code>resources.requests.cpu: 50m</code> — điều kiện bắt buộc để HPA tính được phần trăm tải CPU (<code>Utilization</code>).'
],
[
'<code>apiVersion: autoscaling/v2</code>, <code>kind: HorizontalPodAutoscaler</code>: phiên bản chuẩn hiện hành của HPA trong kỳ thi CKA.',
'<code>scaleTargetRef</code>: trỏ vào Deployment cần tự co giãn; <code>minReplicas: 1</code>, <code>maxReplicas: 5</code>: giới hạn số Pod tối thiểu/tối đa.',
'<code>averageUtilization: 60</code>: giữ mức dùng CPU trung bình quanh 60% của mức request (50m).',
'<code>behavior.scaleDown.stabilizationWindowSeconds: 60</code>: đợi ổn định 60 giây trước khi giảm bớt Pod để tránh co giãn giật cục.'
],
[
'<code>kubectl get hpa api-scale</code> & <code>kubectl describe hpa api-scale</code>: xem tóm tắt ngưỡng target, min/max replicas và chi tiết quy tắc scaleDown.'
]
],
[
[
'<code>kind: CustomResourceDefinition</code> (<code>apiextensions.k8s.io/v1</code>): tên metadata bắt buộc theo chuẩn <code>&lt;plural&gt;.&lt;group&gt;</code> = <code>widgets.cka.lab</code>.',
'<code>names</code>: khai báo tên số nhiều (<code>widgets</code>), số ít (<code>widget</code>), tên loại (<code>Widget</code>) và tên gõ tắt (<code>shortNames: [wd]</code>).',
'<code>openAPIV3Schema</code>: định nghĩa rõ kiểu dữ liệu cho từng trường (<code>tier: string</code>, <code>replicas: integer</code>) để API server tự kiểm tra hợp lệ.'
],
[
'<code>kubectl explain widget.spec</code>: kiểm chứng tài liệu schema vừa tạo đã tích hợp thẳng vào API server.',
'Tạo đối tượng <code>kind: Widget</code> thuộc <code>apiVersion: cka.lab/v1</code> giống hệt như tạo Pod hay Deployment bình thường.'
],
[
'<code>kubectl get wd</code>: dùng tên viết tắt <code>wd</code> vừa khai báo trong <code>shortNames</code>.',
'<code>-o jsonpath=\'{.spec.tier}:{.spec.replicas}\'</code>: trích xuất 2 trường tùy chỉnh ngăn cách bởi dấu hai chấm (ra <code>gold:3</code>).'
]
],
[
[
'<code>kubectl get nodes -o wide</code> & <code>jsonpath</code> lấy <code>kubeletVersion</code>: bước đầu tiên trước mọi ca nâng cấp là đọc chính xác phiên bản hiện tại của cụm để không nâng nhảy cóc quá 1 minor version.'
],
[
'<code>printf \'%s\\n\' ... | tee upgrade-runbook.txt</code>: ghi lại đủ 7 bước nâng cấp chuẩn phòng thi CKA vào tệp <code>upgrade-runbook.txt</code>.',
'Phân biệt sống còn khi thi: <b>Control Plane</b> chạy <code>kubeadm upgrade plan</code> → <code>kubeadm upgrade apply v1.xx.x</code>; <b>Worker Node</b> chạy <code>kubeadm upgrade node</code>; trên <b>mọi node</b> sau khi cài <code>kubelet</code> mới đều bắt buộc chạy <code>systemctl daemon-reload && systemctl restart kubelet</code>!'
],
[
'<code>cat -n upgrade-runbook.txt</code>: in lại quy trình có đánh số dòng để rà soát đúng trình tự trước khi vào luyện đề CK-X CKA-001.'
]
]
]}

const stages=[
['Kiến trúc & dựng cụm','Tự dựng 1 control plane và 2 worker. Giải thích được vì sao API có thể trả lời trước khi node Ready.',[
['Linux, Docker và terminal','k1 k2','Mở Cài đặt từ đầu nếu bạn mới dùng Windows. Trong Bash thử pwd, ls -la và cat /etc/os-release. So tên máy ở terminal và kubectl get nodes. Docker Desktop chạy môi trường lab, containerd chạy container trong node.','02.04 09:37'],
['Đường đi của một Pod','k3 k4 k17','Vẽ lại kubectl → API server → etcd. Scheduler và controller theo dõi API, kubelet gọi runtime qua CRI. Tạo Pod, tìm node, đối chiếu spec với status.','02.09 00:48'],
['Cài công cụ trên ba máy','m1 m2','Ghi lại IP của ba máy. Phân biệt mạng node, Pod và Service. Kiểm tra runtime và cấu hình, chưa chạy init.','11.04 07:26'],
['Khởi tạo và cài mạng','m3 m4','Tìm bốn manifest static Pod trên cp. Đo /readyz trước khi cài CNI, sau đó so trạng thái node. Không sửa manifest đang chạy.','03.24 06:23'],
['Ghép và nhận diện worker','m5 m6','Tạo lệnh join có hạn, chạy trên từng worker. Từ cp kiểm tra đủ ba node và giải thích vì sao hệ này chưa có HA. Xem phần nâng cao về nâng cấp, etcd và HA.','11.04 23:56']
]],
['Workload & lập lịch','Xác định ai tạo Pod, máy nào được chọn, lúc nào cần thay thế bản đang chạy.',[
['Pod, ReplicaSet và Deployment','k5','Ghi tên Pod trước và sau khi xóa một bản sao. DaemonSet giữ tác nhân trên từng máy phù hợp. StatefulSet dùng danh tính ổn định. Job chạy đến khi xong, CronJob tạo Job theo lịch.','03.21 03:07'],
['Tài nguyên và điều kiện chọn máy','k7 m7 k26','Phân biệt nodeSelector với node affinity bắt buộc hoặc ưu tiên. Thực hành PriorityClass và LimitRange tự gán tài nguyên mặc định. Dự đoán nơi bốn replica sẽ chạy rồi xem cột NODE.','03.13 03:59'],
['Cấu hình và thông tin kín','k9 k22','So ConfigMap và Secret (gắn bằng secretKeyRef và volume chỉ đọc). Base64 là cách biểu diễn và không tự bảo mật nội dung.','05.15 02:41'],
['Triển khai phiên bản mới & Sidecar','k10 k25','Trước khi undo hãy chỉ ra revision cần quay lại. Thực hành Init Container chuẩn bị dữ liệu và Native Sidecar (restartPolicy: Always) chia sẻ emptyDir.','05.03 01:05'],
['Giới hạn gián đoạn và mở rộng','m8 k27','HPA v2 điều chỉnh số replica theo metric kèm behavior.scaleDown, PDB đặt giới hạn cho eviction tự nguyện. Tính ngân sách với bốn Pod và minAvailable=3. Giữ nguyên cụm cho tuần 4.','05.30 04:08']
]],
['Mạng & lưu trữ','Theo dấu một yêu cầu từ tên DNS đến container và giải thích dữ liệu được lưu ở đâu.',[
['Địa chỉ và cổng','k6','ClusterIP dùng trong cụm. NodePort thêm cổng trên node, LoadBalancer cần triển khai cân bằng tải hỗ trợ. Truy từ cổng Service đến cổng Pod thật.','02.30 02:16'],
['CoreDNS và giao tiếp giữa Pod','k15','Từ Pod client, thử tên ngắn và tên đầy đủ. Phân biệt phân giải tên, kết nối mạng và kết quả HTTP. kube-proxy của cụm kubeadm xử lý đường đi tới backend Service.','09.26 05:27'],
['CNI và NetworkPolicy','k13','CNI kết nối Pod với mạng. Kiểm tra chính sách chiều vào. Kindnet được dùng cho cụm ba node, Calico và Cilium là lựa chọn để học trên cụm khác. Không cài chồng plugin.','09.15 01:25'],
['Ingress và Gateway API','k16','Đọc host, path, backend. Với Gateway API, Gateway mô tả điểm nhận lưu lượng và HTTPRoute gắn quy tắc tới backend. Cả hai cần controller tương ứng. Lab chấm Ingress.','09.29 09:00'],
['Từ PVC tới ổ lưu trữ','k14','Xác định provisioner, claim, PV và thư mục mount. CSI là giao diện tích hợp driver lưu trữ. Bài này dùng local-path. So trạng thái claim trước và sau khi tạo Pod.','08.14 02:11']
]],
['Quyền & bảo trì cụm','Cấp quyền hẹp, đóng gói cấu hình và bảo trì worker mà vẫn giữ ứng dụng sẵn sàng.',[
['Danh tính, bảo mật và phân quyền','k12 k23 k24','Xác định context, user và namespace. Thực hành SecurityContext (Pod vs Container), ClusterRole/ClusterRoleBinding, kiểm tra bằng --as và dựng tệp KubeConfig riêng.','07.22 02:18'],
['Helm, Kustomize và Operator (CRD)','k18 k19 k28','So đầu ra helm template và kubectl kustomize. Tự tạo CRD và Custom Resource thật trên cụm để hiểu nền tảng Operator.','07.46 01:55'],
['Đóng lịch và rút workload','m9 m10','Ghi lại vị trí web, cordon, kiểm tra rồi drain. Chờ bài 10 tự chấm xong trước khi restart ở bài 11 để ghi nhận tiến trình cũ.','06.03 03:06'],
['Bảo trì và phân phối lại','m11 m12','Khởi động lại kubelet ở đúng worker, uncordon và quan sát. Giải thích vì sao cần cả toleration và selector để đặt Pod reserved đúng chỗ.','06.03 03:38'],
['Khôi phục và nâng cấp cụm','m13 k11 k29','So kết quả gọi IP và gọi Service. Khôi phục cấu hình, thuộc lòng quy trình 7 bước kubeadm upgrade và mở 12 Bài Chuyên Sâu (:8873) để tập backup/restore etcd thật.','06.10 04:06']
]],
['Chẩn đoán sự cố','Đọc dấu hiệu, chọn phép kiểm tra đầu tiên rồi mới sửa. Thực hành các tình huống ở cuối từng buổi.',[
['Pod Pending và PVC','k7 k14','Xem Events để tách lỗi lập lịch, nhãn sai, thiếu CPU và chưa gắn ổ. Dự đoán node sẽ được chọn trước khi đọc cột NODE.','14.08 01:32',0],
['Container không khởi động','k8','Phân biệt chưa tải được image với tiến trình đã chạy rồi thoát. Nếu restart nhiều lần hãy xem logs --previous.','04.06 00:55',2],
['Service và DNS','k20 k15','Tạo lại lỗi selector ở bài 20. Kiểm tra từ client tới DNS, Service, EndpointSlice rồi Pod. Kiểm tra cả chiều mạng đi và đến.','14.02 01:28',4],
['Worker NotReady','worker','Chỉ quan sát cụm đã dựng. Trên worker kiểm tra trạng thái kubelet và 20 dòng nhật ký gần nhất. Không join lại máy đang hoạt động.','14.08 01:32',6],
['Control plane và chứng chỉ','control','Trên cp kiểm tra container và hạn chứng chỉ. Chỉ đọc trạng thái, không init lại. So dấu hiệu mất API với chứng chỉ hết hạn.','07.09 03:14',8]
]],
['Luyện tốc độ & thi thử','Tự gõ lệnh không xem mẫu, nộp bài rồi quay lại những thao tác chưa làm được.',[
['Trích xuất đúng định dạng','k21','Trong 10 phút, lưu tên node ra tệp không có tiêu đề. Đọc tệp và kiểm tra xuống dòng.','15.03 09:07'],
['Thử thách 20 phút','k5 k6 k12','Không nhìn mẫu. Viết lại từ trí nhớ cách tạo Deployment hai bản, Service và quyền chỉ đọc. Nếu đối tượng đã tồn tại, dùng get để đối chiếu thay vì xóa.','02.24 02:16'],
['Thử thách 30 phút','k13 k14 k16 k20','Đọc yêu cầu từng bài, tự gõ và kiểm tra đầu ra bằng describe. Giải quyết Service lỗi trước, sau đó kiểm tra phạm vi policy.','14.02 01:28'],
['Thi thử 120 phút','exam','Đề tự soạn có 17 nhiệm vụ trong namespace cka-mock. Bấm mở để xem quy định, xác nhận riêng mới bắt đầu đếm giờ.',''],
['Chữa bài và ôn lại','history','Ghi ba lỗi làm mất điểm nhiều nhất. Với mỗi lỗi, viết một triệu chứng, một lệnh để xác nhận nguyên nhân và một phép kiểm tra sau khi sửa.','']
]]]
const faults=[
['Pod Pending · FailedScheduling, Insufficient cpu','So requests với Allocatable và phần đã cấp','Tăng giới hạn CPU của container','Scheduler xét requests. Xem kubectl describe node và tài nguyên các Pod đang giữ.'],
['PVC Pending · waiting for first consumer','Xóa StorageClass','Kiểm tra Pod dùng PVC và volumeBindingMode','WaitForFirstConsumer trì hoãn cấp ổ cho tới khi xác định được vị trí phù hợp.'],
['CrashLoopBackOff · RESTARTS tăng','Đọc kubectl logs tên-pod --previous','Đổi type của Service','Tiến trình đã từng chạy. Xem lần thoát trước, mã thoát và probe trong describe.'],
['ImagePullBackOff · manifest unknown','Kiểm tra DNS của Service','Đối chiếu tên image và tag với registry','Container chưa chạy nên log ứng dụng không phải nguồn đầu tiên. Đọc Events để phân biệt sai tag với thiếu quyền kéo.'],
['Service có IP nhưng không có endpoint','Sửa bản ghi tên miền công khai','So selector, nhãn Pod và readiness','DNS có thể đúng dù Service không có backend sẵn sàng.'],
['Tên ngắn lỗi, FQDN của Service vẫn đúng','So namespace của Pod và Service','Khởi động lại toàn bộ CoreDNS','Tên ngắn phụ thuộc search domain. Dùng tên đầy đủ nếu khác namespace.'],
['Worker NotReady · kubelet inactive','Khởi động lại Deployment web','Xem journalctl -u kubelet trên worker','Tìm lỗi dịch vụ, cấu hình và runtime tại máy đó trước khi thay đổi Pod.'],
['IP Pod có thể truy cập trước khi thêm policy, sau đó timeout','Kiểm tra selector và quy tắc ingress, egress','Chỉ đổi tên DNS','Kết nối trực tiếp IP đã bỏ qua DNS. Đối chiếu chính sách cả ở nguồn và đích, kiểm tra plugin có thực thi policy.'],
['API connection refused trên endpoint đúng của cp','Kiểm tra kubelet và crictl ps -a trên cp','Dùng kubectl để xóa Pod API server','Khi API tắt, kiểm tra container và static manifest trực tiếp tại máy điều khiển.'],
['kubectl báo x509 certificate has expired or is not yet valid','Xóa namespace','Kiểm tra giờ hệ thống, hạn chứng chỉ và kubeconfig','So thời gian máy và chứng chỉ của kết nối. Trên cp của kubeadm có thể kiểm tra các chứng chỉ do kubeadm quản lý.']
]

const read=k=>{try{return localStorage.getItem('cka-v1-'+k)}catch{return null}}
const save=(k,v)=>{try{localStorage.setItem('cka-v1-'+k,v)}catch{}}
const ref=t=>t?'<button class="videoStamp" data-stamp="'+t+'">&#9655; Video '+t.slice(0,5)+' &middot; '+t.slice(6)+'</button>':''
const dialog=document.createElement('dialog')
dialog.id='road'
dialog.setAttribute('aria-label','Lộ trình CKA 6 tuần')
document.body.append(dialog)
const isM=location.pathname==='/kubeadm'
const topic=(s,i)=>{
 const [stamp,title,why,q,answer]=theory[s][i]
 const w=stages.findIndex(([,_,d])=>d.some(day=>day[1].split(' ').includes(s+(i+1))))
 const earned=(isM?state:S).done.includes(i)
 return (earned?'<div class="completeMark earned">✓ Đã hoàn thành bài lab</div>':'')+'<div class="intro"><div class="tline"><button data-week="'+w+'">Tuần '+(w+1)+' · Lộ trình 6 tuần ↗</button>'+ref(stamp)+'</div><h3>'+title+'</h3><p>'+why+'</p><details><summary>Thử đoán · '+q+'</summary><p>'+answer+'</p></details></div><div class="stepProgress">Tiến độ thực hành</div>'
}
const explain=(s,i,j)=>{
 const entry=extra[s]?.[i]?.[j]
 if(!entry)return ''
 const body=Array.isArray(entry)?'<ul class="howList">'+entry.map(x=>'<li>'+x+'</li>').join('')+'</ul>':'<p>'+entry+'</p>'
 return '<details class="how"><summary>Giải nghĩa lệnh ở bước '+(j+1)+'</summary>'+body+'</details>'
}
const guides=[
['Nền tảng Linux và các công cụ','pwd cho biết thư mục hiện tại. ls -la liệt kê cả tệp ẩn. cat đọc tệp. grep lọc dòng. Dấu | nối đầu ra với đầu vào, > ghi đè tệp. Trong Bash, Ctrl+C ngắt lệnh đang chạy. Trên máy node, systemctl xem dịch vụ, journalctl đọc nhật ký.','kubectl hỏi API của cụm. crictl hỏi runtime tại một máy. kubeadm khởi tạo và bảo trì. kubelet liên tục bảo đảm Pod được giao đang chạy. Docker Desktop cung cấp môi trường Linux cho lab. Kind và Minikube có thể tạo cụm thử riêng. Nhóm 29 bài thực hành dùng bản phân phối K3s.'],
['Ba máy và ba giao diện','kadm-cp · 172.29.244.10 điều hành cụm và lưu trạng thái. kadm-w1 · .11 và kadm-w2 · .12 chạy ứng dụng. Đây là ba node Linux trong Docker Desktop. Bạn không cần cài thêm VMware hoặc bật ba máy ảo.','CRI là giao diện giữa kubelet và runtime. CNI giúp thiết lập mạng cho Pod. CSI giúp tích hợp hệ thống lưu trữ. Khi debug, xác định lỗi thuộc khởi chạy container, mạng hay gắn ổ để chọn đúng nơi kiểm tra.'],
['Nâng cao · chỉ đọc trên cụm hiện tại','Static Pod do kubelet đọc từ tệp. Chạy ls /etc/kubernetes/manifests trên cp sau bài 03. Một cụm 3 thành viên etcd cần ít nhất 2 thành viên liên lạc để đạt đa số. Hai worker hiện tại không tham gia bỏ phiếu. Xem 10.04 · 07:12.','Trước nâng cấp cần bản sao đã kiểm chứng. Xem kubeadm upgrade plan ở control plane trong môi trường có kết nối, đối chiếu phiên bản và thứ tự nâng cấp. Học lần lượt control plane rồi worker, drain từng máy khi cần, kiểm tra Ready và mở lịch lại. Xem 06.08 · 12:12.','Snapshot etcd chứa trạng thái API, có thể bao gồm dữ liệu nhạy cảm. Phải kiểm tra bản sao và thử khôi phục trên cụm tách biệt. Cần sao lưu riêng dữ liệu ứng dụng trên volume. Xem 06.10 · 04:06. Thêm worker bằng join. Khi loại bỏ máy, cần kiểm tra dung lượng, drain rồi loại bỏ đăng ký và xử lý máy cũ. Các thao tác này chưa có bài chấm riêng.']
]
const num=n=>String(n).padStart(2,'0')
const good=[0,1,0,1,1,0,1,0,0,1]
function result(i,v){
 return (good[i]===v?'Đúng. ':'Chưa đúng. ')+faults[i][3]
}
function challenge(i){
 const f=faults[i],chosen=read('q'+i)
 return '<div class="fault"><b>'+f[0]+'</b>'+[0,1].map(j=>'<button data-case="'+i+'" data-v="'+j+'" aria-pressed="'+(chosen===String(j))+'">'+(j?'B. ':'A. ')+f[j+1]+'</button>').join('')+'<div role="status">'+(chosen==null?'':result(i,+chosen))+'</div></div>'
}
let k,m,week=0
function link(id){
 if(id==='worker'||id==='control')return '<button class="target" data-open="'+id+'">Mở terminal chẩn đoán · '+(id==='worker'?'kadm-w1':'kadm-cp')+' →</button>'
 if(id==='exam'||id==='history')return '<button class="target" data-open="'+id+'">'+(id==='exam'?'Xem quy định thi thử':'Xem bài đã nộp')+' →</button>'
 const ix=Number(id.slice(1))-1, data=id[0]==='k'?k:m
 if(!data)return '<span>Hãy nộp bài thi trước khi mở kubeadm</span>'
 const done=data.done.includes(ix)
 return '<button data-open="'+id+'" class="target '+(done?'cleared':'')+'"><small>'+(done?'✓ ':'')+(id[0]==='k'?'K3s':'kubeadm')+' '+num(ix+1)+'</small>'+esc((data.labs||data.course)[ix].title)+' →</button>'
}
function progress(w,j){
 const [,ids,,,test]=stages[w][2][j]
 const checks=[]
 for(const id of ids.split(' ')){
  if(id==='exam')checks.push(k.history.length>0)
  else if(id==='history')checks.push(k.history.some(h=>String(h.start)===read('reviewed')))
  else if(/^[km]\d+$/.test(id))checks.push((id[0]==='k'?k:m)?.done.includes(Number(id.slice(1))-1))
 }
 if(test!=null)for(const q of [test,test+1])checks.push(read('q'+q)===String(good[q]))
 const auto=checks.length>0&&checks.every(Boolean)
 return {auto,done:auto||read('day'+w+j)==='1',n:checks.filter(Boolean).length,max:checks.length}
}
function syncDays(){
 let total=0
 stages.forEach((s,w)=>{
  let count=0
  s[2].forEach((_,j)=>{
   const p=progress(w,j)
   if(p.done){total++;count++}
   if(w!==week)return
   const box=dialog.querySelector('[data-day="'+w+j+'"]')
   box.checked=p.done
   box.disabled=p.auto
   const badge=box.closest('.day').querySelector('.completeMark')
   badge.classList.toggle('earned',p.auto)
   badge.textContent=p.auto?'✓ Đã hoàn thành':p.done?'✓ Tự đánh dấu':p.n+'/'+p.max+' tiêu chí'
  })
  dialog.querySelector('.weekNav [data-week="'+w+'"] small').textContent='Tuần '+(w+1)+' · '+(count===5?'✓':count+'/5')
 })
 dialog.querySelector('#lessonsCount').textContent=total+'/30 buổi hoàn thành'
}
function show(w){
 const [title,goal,days]=stages[w]
 week=w;save('week',w)
 dialog.innerHTML='<div class="roadTop"><div><div class="eyebrow">KubeLab &nbsp; / &nbsp; Certified Kubernetes Administrator</div><h2>Lộ trình CKA · 6 tuần</h2></div><button aria-label="Đóng lộ trình" data-shut>✕</button></div>'+
 '<div class="roadStats"><b id="lessonsCount"></b><span>'+k.done.length+'/'+k.labs.length+' K3s · '+(m?m.done.length:'–')+'/13 kubeadm đạt</span><span id="faultScore"></span></div>'+
 '<div class="weekNav">'+stages.map((s,i)=>'<button data-week="'+i+'" aria-pressed="'+(w===i)+'"><small>Tuần '+(i+1)+'</small><strong>'+['Dựng cụm','Workload','Mạng & ổ đĩa','Quản trị','Xử lý lỗi','Thi thử'][i]+'</strong></button>').join('')+'</div>'+
 '<div class="roadScroll"><h2>'+title+'</h2><p>'+goal+'</p><p class="focus">Gợi ý mỗi buổi · 15 phút hiểu cơ chế, 35 phút tự gõ và kiểm tra. Buổi thi riêng 120 phút. Buổi học tự tích khi đạt các lab và câu chẩn đoán đi kèm. Bạn vẫn có thể tự đánh dấu để theo dõi riêng.</p>'+
 (w===0?guides.map(([h,...p])=>'<details><summary>'+h+'</summary>'+p.map(t=>'<p>'+t+'</p>').join('')+'</details>').join(''):'')+
 days.map(([h,ids,body,stamp,test],i)=>'<section class="day"><div class="tline"><label><input type="checkbox" data-day="'+w+i+'" '+(read('day'+w+i)==='1'?'checked':'')+'>Buổi '+num(w*5+i+1)+' · '+h+'</label><span class="completeMark" role="status"></span>'+ref(stamp)+'</div><p>'+body+'</p><div class="targets">'+ids.split(' ').map(link).join('')+'</div>'+(test!=null?challenge(test)+challenge(test+1):'')+'</section>').join('')+
 '<details><summary>Trọng số và tài liệu đối chiếu</summary><p>Xử lý sự cố 30% · Kiến trúc, cài đặt và cấu hình 25% · Dịch vụ và mạng 20% · Workload và lập lịch 15% · Lưu trữ 10%.</p><p>Lịch 6 tuần là đề xuất tự học. Các mốc theo phụ đề Anh trong khóa Certified Kubernetes Administrator with Practice Tests. Tên, IP và plugin đã được điều chỉnh cho máy lab. Những phần nâng cao được giới thiệu để đọc thêm.</p>'+
 [['Đề cương CNCF','https://www.cncf.io/training/certification/cka/'],['Kiến trúc','https://kubernetes.io/docs/concepts/architecture/'],['Dựng cụm','https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/'],['Drain','https://kubernetes.io/docs/tasks/administer-cluster/safely-drain-node/'],['crictl','https://kubernetes.io/docs/tasks/debug/debug-cluster/crictl/']].map(([n,url])=>'<a target="_blank" rel="noreferrer" href="'+url+'">'+n+' ↗</a> ').join('')+'</details>'+
 '<div class="tline"><button data-week="'+(w-1)+'" '+(!w?'disabled':'')+'>← Tuần trước</button><button class="primary" '+(w<5?'data-week="'+(w+1)+'"':'data-shut')+'>'+(w<5?'Tuần tiếp →':'Quay lại lab')+'</button></div></div>'
 countScore()
 if(!dialog.open)dialog.showModal()
 dialog.querySelector('.roadScroll').scrollTop=0
}
function countScore(){
 syncDays()
 dialog.querySelector('#faultScore').textContent=good.filter((g,i)=>read('q'+i)===String(g)).length+'/10 chẩn đoán đúng'
}
async function open(w){
 try{
  if(!isM&&S.exam)return message('Đang thi thử. Lộ trình mở lại sau khi nộp bài.')
  const [kr,mr]=await Promise.all([fetch('/state'),fetch('/nodes-info',{method:'POST',headers:{'Content-Type':'application/json'},body:'{}'})])
  if(!kr.ok||!mr.ok)throw Error('Chưa đọc được tiến độ. Mở lại bằng tệp .cmd.')
  k=await kr.json();m=await mr.json()
  show(stages[w]?w:Number(read('week'))||0)
 }catch(e){(isM?toast:message)(e.message)}
}
async function go(id){
 dialog.close()
 if(id==='worker'||id==='control'){
  if(!isM){location.href='/kubeadm#'+id;return}
  const worker=id==='worker',node=worker?'kadm-w1':'kadm-cp'
  const probes=worker?[
   ['systemctl status kubelet --no-pager','Tìm Active và thời điểm đổi trạng thái. Nếu dịch vụ không chạy, đọc log trước khi sửa.'],
   ['journalctl -u kubelet -n 20 --no-pager','Đọc thời điểm và lỗi gần nhất. Phân biệt lỗi kết nối API, chứng chỉ và runtime.'],
   ['crictl ps -a','Xem các container ở máy này, kể cả những container đã thoát.']]:
   [['ls /etc/kubernetes/manifests','Tìm manifest etcd, kube-apiserver, kube-scheduler và kube-controller-manager.'],
   ['crictl ps -a','Đọc STATE và ATTEMPT. Nếu API đã dừng, xem crictl logs kèm ID của container lỗi.'],
   ['kubeadm certs check-expiration','Đọc EXPIRES và RESIDUAL TIME. Kiểm tra cả đồng hồ máy và kubeconfig phía client trước khi kết luận.']]
  showShell(false);select(node)
  document.querySelector('article').innerHTML='<div class="eyebrow">Tuần 5 · Quan sát cụm đã dựng</div><h1>'+ (worker?'Kiểm tra worker':'Kiểm tra control plane')+'</h1><p>Chạy từng lệnh trên '+node+' sau khi hoàn thành tuần 1. Không tạo lỗi trên cụm. Hai câu chẩn đoán được chấm riêng trong lộ trình.</p>'+probes.map(([cmd,hint],j)=>'<p>'+hint+'</p>'+reveal(j,'<div class="cmd"><div class="cmdrow">'+node+'<div class="right"><button data-action="machine" data-node="'+node+'">Mở terminal</button></div></div><pre>'+cmd+'</pre></div>')).join('')+'<button class="primary" data-week="4">Trả lời tình huống tuần 5</button>'
  document.querySelector('article').scrollTop=0
  document.querySelector('footer').innerHTML='<button data-backlab class="outline">Quay về bài đang học</button>'
  return
 }
 if(id==='history'||id==='exam'){
  if(isM)location.href='/#'+id
  else if(id==='exam')exam()
  else showHistory()
  return
 }
 const i=Number(id.slice(1))-1
 if((id[0]==='m')!==isM){location.href=(isM?'/':'/kubeadm')+'#bai-'+(i+1);return}
 if(!isM)return navigate(i)
 if(state.phase!=='ready'){target=i;return toast('Mở cụm để tiếp tục bài đã chọn.')}
 await call('nodes-go',{i});showShell(false);draw()
}
document.addEventListener('click',async e=>{
 const b=e.target.closest('button')
 if(e.target===dialog)dialog.close()
 if(!b)return
 const d=b.dataset
 try{
 if('openRescue' in d){
  const tab=window.open('about:blank','_blank')
  try{
   const r=await fetch('/open-rescue',{method:'POST',headers:{'Content-Type':'application/json'},body:'{}'})
   const v=await r.json()
   if(!r.ok||!v.url)throw Error(v.error||'Không mở được 12 Bài Chuyên Sâu.')
   if(tab)tab.location.href=v.url
   else location.href=v.url
  }catch(err){if(tab)tab.close();throw err}
 }
 if('backlab' in d)draw()
 if('week' in d){if(dialog.open)show(+d.week);else await open(+d.week)}
 if('shut' in d)dialog.close()
 if('open' in d)await go(d.open)
 if('case' in d){
  const i=+d.case,v=+d.v;save('q'+i,v)
  b.parentNode.querySelectorAll('button').forEach(x=>x.setAttribute('aria-pressed',x===b))
  b.parentNode.querySelector('[role=status]').textContent=result(i,v)
  countScore()
 }
 }catch(err){(isM?toast:message)(err.message)}
})
dialog.addEventListener('change',e=>{
 if(!e.target.matches('[data-day]'))return
 save('day'+e.target.dataset.day,e.target.checked?'1':'0')
 syncDays()
})
const fragment=location.hash.slice(1)
const parts=fragment.split('/')
const route=parts.length===2?parts[1]:parts[0]
const key=/^[a-f0-9]{64}$/.test(parts[0])?parts[0]:''
let target=/^bai-\d+$/.test(route)?Number(route.slice(4))-1:-1,started=false
async function start(){
 if(!isM&&S.exam)return
 if(!started){
  started=true
  if(route==='lo-trinh')await open()
  if(!isM&&route==='exam')exam()
  if(!isM&&route==='history')showHistory()
  if(isM&&(route==='worker'||route==='control'))await go(route)
 }
 if(target>=0&&target<theory[isM?'m':'k'].length&&(!isM||state.phase==='ready')){
  const i=target;target=-1
  await go((isM?'m':'k')+(i+1))
 }
}
return {go,topic,hint,open,start,key,stages,theory,extra,reviewed:start=>save('reviewed',start)}
})()

const stepTicks=(()=>{
 const multi=location.pathname==='/kubeadm'
 document.addEventListener('paste',event=>{
  if(!event.target.closest('#shell,#shells'))return
  if(!multi&&S?.exam)return
  if(multi&&state?.index===4&&state.names.slice(1).includes(active)){
   const line=event.clipboardData?.getData('text/plain')?.trim()||''
   if(/^kubeadm[ \t]+join[ \t]+[a-zA-Z0-9.:_\- \t=]+$/.test(line))return
  }
  event.preventDefault()
  event.stopImmediatePropagation()
  ;(multi?toast:message)('Hãy tự gõ lệnh để luyện nhớ.')
 },true)
 const prefix='cka-step-v2-'+(multi?'m':'k')+'-'
 const current=()=>multi?state?.index:S?.exam?null:S?.lesson
 const lesson=i=>multi?state.course[i]:S.labs[i]
 const commandList=code=>{
  if(!code)return ['kubeadm join']
  const result=[]
  let block=[]
  for(const line of code.trim().split('\n')){
   if(block.length||line.includes("<<'EOF'")){
    block.push(line)
    if(line==='EOF'){result.push(block.join('\n'));block=[]}
   }else if(line.trim())result.push(line)
  }
  return result
 }
 function normalize(line){
  const [first,...rest]=line.trim().replace(/\\\s*\n/g,' ').split('\n')
  const base=first.trim().replace(/^k\s+/,'kubectl ').replace(/\s+/g,' ').replace(/^kubectl get (nodes?|no)\b/,'kubectl get nodes').replace(/^kubectl get (pods?|po)\b/,'kubectl get pods').replace(/ --([\w-]+) /g,(s,key)=>['image','port','target-port','name','replicas','timeout','selector','field-selector','config'].includes(key)?' --'+key+'=':s).replace(/\s*\|\s*(?!\|)/g,'|')
  return [base,...rest.filter(x=>x.trim()).map(x=>x.trimEnd())].join('\n')
 }
 const cache={}
 function marks(i){
  if(!cache[i]){
   try{cache[i]=JSON.parse(localStorage.getItem(prefix+i))||{}}catch{cache[i]={}}
  }
  return cache[i]
 }
 function persist(i){try{localStorage.setItem(prefix+i,JSON.stringify(cache[i]))}catch{}}
 function clear(){
  for(let i=0;i<(multi?13:29);i++){cache[i]={};persist(i)}
 }
 function paint(){
  const i=current()
  if(i==null)return false
  const steps=lesson(i).steps, boxes=document.querySelectorAll('article .step')
  if(boxes.length!==steps.length)return false
  let done=0
  boxes.forEach((box,j)=>{
   const row=box.querySelector('.row'),num=row.querySelector('.num')
   const cmds=commandList(steps[j].code),count=cmds.filter((_,l)=>marks(i)[j+'-'+l]).length
   const ok=count===cmds.length
   if(ok)done++
   box.classList.toggle('stepOK',ok)
   num.textContent=ok?'✓':String(j+1)
   let badge=row.querySelector('.stepStatus')
   if(!badge){badge=document.createElement('small');badge.className='stepStatus';badge.setAttribute('role','status');row.append(badge)}
   badge.textContent=ok?'Đã xong':count+'/'+cmds.length+' lệnh'
  })
  const title=document.querySelector('article .stepProgress')
  if(title){
   let label=document.querySelector('article .stepCount')
   if(!label){label=document.createElement('span');label.className='stepCount';title.append(label)}
   label.textContent=done+'/'+steps.length+' bước'
  }
  return done===steps.length
 }
 let timer
 function grade(){
  clearTimeout(timer)
  const i=current()
  if(i==null||!paint()||(!multi&&answer==null))return
  timer=setTimeout(async()=>{
   if(current()!==i||!paint())return
   if(multi?waiting:busy)return grade()
   if(multi){
    waiting=true
    try{
     await call('nodes-check',{i})
     score(true)
     if(state.done.includes(i)&&!document.querySelector('article .completeMark'))document.querySelector('article .intro')?.insertAdjacentHTML('beforebegin','<div class="completeMark earned">✓ Đã hoàn thành bài lab</div>')
    }catch(e){toast(e.message)}finally{waiting=false}
   }else{
    busy=true
    try{
     feedback=await request('check',{i,answer})
     if(feedback.done)S.done=feedback.done
     displayFeedback();sidebar();icons()
     if(feedback.ok&&!document.querySelector('article .completeMark'))document.querySelector('article .intro')?.insertAdjacentHTML('beforebegin','<div class="completeMark earned">✓ Đã hoàn thành bài lab</div>')
    }catch(e){message(e.message)}finally{busy=false}
   }
  },450)
 }
 function attach(term,node){
  term.parser.registerOscHandler(6339,raw=>{
   const i=current()
   if(i==null||!raw.startsWith('0;'))return true
   let line
   try{line=normalize(new TextDecoder().decode(Uint8Array.from(atob(raw.slice(2)),c=>c.charCodeAt(0))))}catch{return true}
   let changed=false
   for(const [j,step] of lesson(i).steps.entries()){
    if(multi&&step.node!==node)continue
    const cmds=commandList(step.code)
    for(const [l,cmd] of cmds.entries()){
     if(normalize(cmd)!==line)continue
     const id=j+'-'+l
     if(!marks(i)[id]){marks(i)[id]=true;changed=true}
     break
    }
    if(changed)break
   }
   if(changed){persist(i);grade()}
   return true
  })
 }
 return {paint,grade,attach,clear}
})()
