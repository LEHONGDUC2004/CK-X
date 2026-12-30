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
['Trích xuất chính xác','Tên trường trong JSONPath phân biệt chữ hoa và chữ thường. range lặp qua một mảng. Dấu > lưu kết quả mà không in ra màn hình, còn tee vừa lưu vừa hiện.','Tự trích xuất tên tất cả Pod trong namespace bằng cùng mẫu JSONPath.']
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
['Dùng jq lấy tên node đầu tiên từ JSON.','Lưu tên mọi node vào nodes.txt bằng JSONPath, mỗi tên một dòng rồi đọc lại.']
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
['15.03 09:07','Đi từ cấu trúc đến giá trị','get nodes trả một danh sách có trường items. Mỗi phần tử chứa metadata.name. JSONPath giúp lấy đúng trường khi đề yêu cầu tệp chỉ chứa tên, không kèm tiêu đề bảng.','Vì sao items[0] có thể đúng trong lab mà sai khi có nhiều node?','Chỉ số 0 lấy phần tử đầu. range trên items[*] lặp qua toàn bộ kết quả. Thêm xuống dòng trong mỗi vòng để hai tên không bị dính vào nhau.']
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
['hostname giúp tránh nhầm máy. eth0 cho biết IP của node. active xác nhận runtime đang chạy. ip_forward bằng 1 cho phép Linux chuyển tiếp gói IPv4. ls chỉ liệt kê bộ cài.','&& chỉ chạy phần kế tiếp khi phần trước thành công. sha256sum đối chiếu nội dung với danh sách đi kèm. install đặt tệp vào PATH với quyền 0755. enable đăng ký khởi động, không tự xác nhận dịch vụ đang chạy.','Bộ cài ở mỗi máy có hệ thống tệp riêng. Chạy trên w1, kiểm tra ba dòng OK. Nếu kiểm tra tổng kiểm lỗi, dừng lại và kiểm tra nguồn trước khi cài.','Worker 2 cũng cần kubelet riêng. Việc cài kubectl trên worker để tiện học không tự cấp quyền quản trị. So phiên bản cả ba máy.'],
['Lệnh đầu mô tả image kubeadm cần. crictl đọc kho image của runtime trên máy này. Có image chưa có nghĩa container đang chạy.','Dấu --- tách bốn tài liệu YAML. Lần lượt cấu hình node đầu tiên, mạng chung, dịch vụ kubelet và kube-proxy. criSocket là đường dẫn kubelet dùng để trao đổi với containerd.','Nếu validate báo lỗi kiểu dữ liệu hãy sửa tệp trước. Nếu preflight báo cổng bận, kiểm tra cụm đã được dựng chưa. Không bỏ qua mọi lỗi để chạy tiếp.'],
['Chỉ chạy ở kadm-cp. Hai cờ skip giới hạn thông tin bí mật in ra màn hình. Hãy chờ tới khi init hoàn thành.','kubectl mặc định tìm $HOME/.kube/config. Quyền 0600 chỉ cho chủ tệp đọc và ghi. Tệp này có quyền quản trị cụm nên giữ trên máy điều khiển.','ls kiểm tra đầu vào kubelet. /readyz kiểm tra máy chủ API. get pods cho biết các thành phần đã chạy ra sao. CoreDNS có thể Pending ở bước này.'],
['grep -A1 in cả dòng kế tiếp để xem CIDR. apply gửi manifest mạng. wait chỉ đợi điều kiện trong 120 giây, hết thời gian không tự gỡ plugin.','So DESIRED với READY của DaemonSet. Sau khi join, số tác nhân sẵn sàng phải tăng theo số node đủ điều kiện.'],
['--ttl 30m giới hạn thời gian dùng token để gia nhập. Token hết hạn không đẩy node đã đăng ký ra ngoài.','Dán nguyên lệnh vừa tạo vào w1, không kèm dấu nhắc. Không sao chép admin.conf. Nếu không tìm được API, kiểm tra IP và cổng 6443.','Dùng cùng lệnh còn hạn trên w2. Nếu đã hết hạn, tạo lệnh mới trên cp. Mỗi worker có hostname khác nhau và chỉ cần join một lần.','-o wide hiển thị thêm IP hoặc node tùy tài nguyên. So bảng Node với vị trí các Pod hệ thống để thấy thành phần nào chạy trên mỗi máy.'],
['--overwrite cho phép đổi giá trị nhãn cũ. Gắn nhãn trên node rồi mới dùng nodeSelector cho Pod.','Nếu bộ lọc không trả gì, xem lại khóa, giá trị, chữ hoa và loại tài nguyên. Nhãn của Node và nhãn của Pod nằm trên hai đối tượng khác nhau.'],
['selector của Deployment xác định các Pod nó quản lý. template là mẫu sinh Pod. Bộ chọn trong topologySpreadConstraints xác định nhóm được tính khi chia tải.','rollout status theo dõi phiên bản ứng dụng. get pods cho biết vị trí từng bản sao. Đếm theo NODE thay vì chỉ nhìn chữ Running.'],
['web-budget chọn Pod bằng app=web. minAvailable là số cần sẵn sàng, không phải số có thể xóa.','So Current Healthy với Desired Healthy. Khi ngân sách bằng 0, kiểm tra readiness và tài nguyên còn trống trên máy khác.'],
['Chạy từ cp, đối tượng nhận thay đổi là w1. Cordon không tắt máy và cũng không dừng kubelet.','-l chọn nhóm ứng dụng, --field-selector lọc theo trường nodeName. Kết hợp cả hai cho biết số Pod web cần rút.'],
['Nếu eviction bị chặn, xem PDB và Events của Pod thay thế. Đợi nó Ready thay vì xóa PDB để ép qua. --timeout giới hạn thời gian lệnh đợi.','-A cho thấy cả tác nhân hệ thống. So tên và vị trí Pod mới với bài trước, xác nhận đủ replica rồi chờ kết quả tự chấm.'],
['systemctl tác động lên máy đang mở terminal. journalctl -u lọc đúng dịch vụ, -n 6 lấy sáu dòng cuối. Phải thực hiện tại w1.','Chờ Ready trước khi cho phép lịch mới. Node vừa khởi động lại có thể cần thời gian báo trạng thái về API.','Theo dõi rollout tới khi hoàn tất. Đây là thay Pod của ứng dụng, khác với khởi động lại dịch vụ kubelet ở bước 1.'],
['dedicated là khóa, labs là giá trị, NoSchedule là hiệu ứng. Taint gắn trên Node.','Đối chiếu từng trường key, value và effect. operator Equal yêu cầu khớp giá trị. sleep giữ Pod hoạt động để làm máy khách ở bài cuối.','Đọc cột NODE của reserved. Nếu còn Pending, xem Events bằng kubectl describe pod reserved và tìm nhãn hoặc taint chưa khớp.'],
['Dấu trừ cuối gỡ taint cụ thể. expose tạo Service từ selector của Deployment. Cả hai cổng đều là 80 nên dễ nhầm vai trò của chúng.','-T 5 giới hạn thời gian đợi của wget. -qO- in nội dung ra đầu ra chuẩn. head chạy ở shell bên ngoài Pod để rút gọn HTML.','$(...) ghi đầu ra vào biến ip ở terminal cp. Hãy chắc chắn biến có địa chỉ trước khi gọi. wget chạy ở Pod reserved, không phải ở cp.']
],
k:[
['--client không đọc trạng thái server. Lệnh chạy được chứng minh Bash tìm thấy kubectl trong PATH.','--minify giữ cấu hình đang dùng. jsonpath lấy riêng namespace. Nếu cấu hình không chỉ định, kubectl thường dùng default.','Đọc NAME, STATUS, ROLES rồi đến INTERNAL-IP. Ready chưa đảm bảo ứng dụng đang khỏe.','--no-headers bỏ dòng tiêu đề. awk lấy hai cột đầu. tee ghi đè node.txt. Dùng cat để đối chiếu tệp với màn hình.'],
['can-i hỏi bộ phân quyền trước khi thao tác. Mã thoát 1 của câu trả lời no được kiểm tra bởi test. Không có node nào bị xóa.','status là dữ liệu do hệ thống báo về. Chuỗi trước dấu :// là runtime, phần sau là phiên bản. echo thêm dòng trống để dấu nhắc không dính vào kết quả.'],
['run tạo Pod đơn, không kèm Deployment tự tái tạo. Nếu tên đã tồn tại hãy xem get trước khi sửa.','wait dừng khi điều kiện Ready đúng hoặc hết hạn. RUNNING mô tả giai đoạn, READY thể hiện khả năng phục vụ.','Dấu -- phân cách tham số kubectl và lệnh trong Pod. wget gọi máy chủ bên trong, head chỉ hiển thị các dòng đầu.'],
['explain tra cấu trúc API, không cần tạo Pod mẫu. Tìm kiểu danh sách của containers và các trường con.','> ghi đè tệp, EOF đóng khối văn bản. metadata.name đặt tên Pod, spec.containers[].name đặt tên container.','--dry-run=server kiểm tra mà chưa lưu. -f đọc tệp. -l track=blue tìm đúng nhãn sau khi áp dụng.'],
['Đọc từ Deployment xuống ReplicaSet rồi Pod. rollout status giúp chờ trạng thái thay vì đoán số giây cần ngủ.','scale thay số bản sao mong muốn. So DESIRED của ReplicaSet với số dòng Pod Ready.','$(...) tìm tên Pod hiện tại, --wait=false trả về ngay. Có thể thấy cả Pod cũ Terminating và Pod mới đang khởi động.'],
['--show-labels làm lộ khóa app mà Service cần chọn. Làm bài 05 nếu chưa có shop.','expose suy ra selector từ Deployment. --port mở cổng Service, --target-port là nơi Nginx lắng nghe.','svc là tên rút gọn của Service. Nhãn kubernetes.io/service-name liên kết EndpointSlice với Service tương ứng.'],
['-L thêm cột chứa giá trị nhãn hệ điều hành để đối chiếu với nodeSelector.','nodeSelector lọc node Linux. requests dành chỗ khi xếp lịch. limits kiểm soát mức dùng lúc chạy.','Trong Events, Scheduled cho biết đã chọn máy. Nếu chưa được chọn, đọc thông báo FailedScheduling.'],
['--restart=Never giữ lại trạng thái hoàn tất. sh -c cho phép chạy lần lượt echo và sleep trong container.','Đợi Succeeded vì công việc có điểm kết thúc. tee lưu lại chính nội dung ứng dụng ghi ra.','describe xem sự kiện do hệ thống ghi nhận. Đừng tìm dòng order-42-ok của ứng dụng ở đây.'],
['--from-literal tạo một khóa MODE với giá trị training. Kiểm tra bằng kubectl get cm settings -o yaml.','envFrom tham chiếu theo tên trong cùng namespace. Thiếu ConfigMap có thể gây CreateContainerConfigError.','printenv đọc giá trị thật trong tiến trình mới của container. So nó với ConfigMap để phát hiện Pod đang dùng cấu hình cũ.'],
['Đợi bản đầu hoạt động để có mốc so sánh. Nếu bản đầu đã lỗi thì rollback chưa có bản tốt.','COLOR nằm trong spec.template nên sửa biến môi trường tạo revision. Đổi riêng replicas không tạo revision mẫu mới.','undo chọn mẫu cũ. Chờ rollout status và kiểm tra lại template. Số revision có thể tăng dù nội dung trở về bản trước.'],
['--dry-run=client -o yaml tạo bản khai trên terminal. Dấu > lưu nó trước khi apply.','patch chỉ thay trường data.stage trên cụm. cat backup.yaml vẫn phải cho thấy stable.','apply đưa trường đó về giá trị tốt. jsonpath kiểm tra trực tiếp dữ liệu trên API thay vì đọc lại tệp.'],
['ServiceAccount tồn tại trong namespace. Việc tạo danh tính chưa tự cấp Role read-pods.','--verb giới hạn thao tác. --resource chỉ giới hạn trên Pod. Không dùng dấu sao nếu chỉ cần đọc.','Biến ns lấy namespace từ context. Kiểm tra cả mục Role và Subjects của RoleBinding để tránh cấp nhầm.'],
['Xem policy khác trước khi kết luận. Một luồng có thể được cho phép bởi policy cùng chọn Pod.','ingress: [] là danh sách rỗng. Khác với một quy tắc rỗng trong danh sách, vốn có thể cho phép mọi nguồn vào.','Xác nhận PodSelector và Policy Types. Nếu chưa có Pod đích, đây chỉ là phép kiểm cấu hình.'],
['Đọc PROVISIONER và VOLUMEBINDINGMODE để dự đoán thời điểm cấp ổ.','128Mi là lượng lưu trữ yêu cầu. Đừng nhầm với RAM của container.','Tên data nối volumeMounts với volumes. claimName nối volume với PVC cache-data. Đợi Bound trước khi kiểm tra tệp.','Dấu > nằm trong sh -c nên tệp được ghi bên trong Pod. Đọc lại ngay chứng minh ghi được. Muốn kiểm chứng độ bền cần gắn lại cùng PVC vào Pod khác.'],
['Kiểm tra Service của bài 06 còn tồn tại, đặc biệt cổng phía client.','sleep giữ máy khách chạy trong bốn giờ. Nếu đã kết thúc, tạo lại Pod client trước khi exec.','nslookup dùng tên đầy đủ, wget dùng tên ngắn. tee ở sau dấu ống nên response.txt nằm trên terminal học.'],
['Phần trước = chọn host và tiền tố đường dẫn. Phần sau chỉ Service và cổng Service.','Đọc Rules, Backends và Events. Thiếu địa chỉ có thể do chưa có controller thích hợp hoặc chưa được cấp địa chỉ.'],
['Tìm phiên bản kubelet trong nodeInfo. Đây là phiên bản tác nhân, không phải kết quả version --client.','printf chỉ ghi các bước vào tệp. Chọn tab kubeadm để thực thi trên cụm riêng.','cat -n đánh số dòng. Tự giải thích vì sao worker cần biết địa chỉ API trước khi join.'],
['Chart.yaml mô tả gói. values.yaml cung cấp dữ liệu. templates chứa mẫu sẽ dựng thành tài nguyên.','Release.Name lấy từ tên cài đặt. quote giữ giá trị ở kiểu chuỗi. helm template chỉ xem trước.','upgrade --install tạo khi chưa có, cập nhật khi đã có. Đối chiếu release và data.shade trong ConfigMap.'],
['configMapGenerator tạo dữ liệu REGION. namePrefix thay tên đầu ra. Ví dụ tắt hậu tố để dễ so với tên khi chấm.','kubectl kustomize chỉ in YAML kết quả. apply -k đọc cả thư mục biến đổi rồi mới gửi lên API.'],
['Service faulty có selector sai có chủ đích. Tạo nó không thay đổi Service store đã hoạt động.','So từng khóa của Selector với LABELS. EndpointSlice không có địa chỉ dùng được là dấu hiệu thiếu backend.','patch chỉ thay app, giữ cấu hình cổng. Đợi bộ điều khiển cập nhật rồi đối chiếu lại endpoints.'],
['jq hiển thị chuỗi có ngoặc kép. Dùng bước này xác minh đường dẫn trường trước khi định dạng kết quả.','range mở vòng lặp, end kết thúc. Dấu > ghi đè nodes.txt. Dùng cat xác nhận mỗi dòng chỉ có tên máy.']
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
['Tài nguyên và điều kiện chọn máy','k7 m7','Phân biệt nodeSelector với node affinity bắt buộc hoặc ưu tiên. Pod affinity cân nhắc vị trí Pod khác. Dự đoán nơi bốn replica sẽ chạy rồi xem cột NODE.','03.13 03:59'],
['Cấu hình và thông tin kín','k9','So cấu hình và biến môi trường. Với Secret, chỉ thử dữ liệu giả. Base64 là cách biểu diễn và không tự bảo mật nội dung.','05.15 02:41'],
['Triển khai phiên bản mới','k10','Trước khi undo hãy chỉ ra revision cần quay lại. Readiness quyết định khả năng phục vụ, liveness có thể gây restart. Startup probe cho ứng dụng thêm thời gian khởi động trước hai phép kiểm kia.','05.03 01:05'],
['Giới hạn gián đoạn và mở rộng','m8','HPA điều chỉnh số replica theo metric, PDB đặt giới hạn cho eviction tự nguyện. Tính ngân sách với bốn Pod và minAvailable=3. Giữ nguyên cụm cho tuần 4.','05.30 04:08']
]],
['Mạng & lưu trữ','Theo dấu một yêu cầu từ tên DNS đến container và giải thích dữ liệu được lưu ở đâu.',[
['Địa chỉ và cổng','k6','ClusterIP dùng trong cụm. NodePort thêm cổng trên node, LoadBalancer cần triển khai cân bằng tải hỗ trợ. Truy từ cổng Service đến cổng Pod thật.','02.30 02:16'],
['CoreDNS và giao tiếp giữa Pod','k15','Từ Pod client, thử tên ngắn và tên đầy đủ. Phân biệt phân giải tên, kết nối mạng và kết quả HTTP. kube-proxy của cụm kubeadm xử lý đường đi tới backend Service.','09.26 05:27'],
['CNI và NetworkPolicy','k13','CNI kết nối Pod với mạng. Kiểm tra chính sách chiều vào. Kindnet được dùng cho cụm ba node, Calico và Cilium là lựa chọn để học trên cụm khác. Không cài chồng plugin.','09.15 01:25'],
['Ingress và Gateway API','k16','Đọc host, path, backend. Với Gateway API, Gateway mô tả điểm nhận lưu lượng và HTTPRoute gắn quy tắc tới backend. Cả hai cần controller tương ứng. Lab chấm Ingress.','09.29 09:00'],
['Từ PVC tới ổ lưu trữ','k14','Xác định provisioner, claim, PV và thư mục mount. CSI là giao diện tích hợp driver lưu trữ. Bài này dùng local-path. So trạng thái claim trước và sau khi tạo Pod.','08.14 02:11']
]],
['Quyền & bảo trì cụm','Cấp quyền hẹp, đóng gói cấu hình và bảo trì worker mà vẫn giữ ứng dụng sẵn sàng.',[
['Danh tính và phân quyền','k12','Xác định context, user và namespace. TLS xác minh danh tính ở kết nối, RBAC xét quyền hành động. Role giới hạn trong namespace. ClusterRole có thể dùng với RoleBinding hoặc ClusterRoleBinding tùy phạm vi cần cấp.','07.22 02:18'],
['Helm, Kustomize và Operator','k18 k19','So đầu ra helm template và kubectl kustomize. CRD bổ sung kiểu tài nguyên cho API. Operator có controller theo dõi và điều chỉnh tài nguyên tùy chỉnh.','07.46 01:55'],
['Đóng lịch và rút workload','m9 m10','Ghi lại vị trí web, cordon, kiểm tra rồi drain. Chờ bài 10 tự chấm xong trước khi restart ở bài 11 để ghi nhận tiến trình cũ.','06.03 03:06'],
['Bảo trì và phân phối lại','m11 m12','Khởi động lại kubelet ở đúng worker, uncordon và quan sát. Giải thích vì sao cần cả toleration và selector để đặt Pod reserved đúng chỗ.','06.03 03:38'],
['Kiểm tra liên node và khôi phục','m13 k11','So kết quả gọi IP và gọi Service. Chỉ khôi phục ConfigMap trong K3s. Đọc quy trình snapshot etcd trong phần nâng cao. Nếu reserved đã kết thúc, tạo lại theo bài 12 trước khi kiểm tra.','06.10 04:06']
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
const explain=(s,i,j)=>'<details class="how"><summary>Giải nghĩa lệnh ở bước '+(j+1)+'</summary><p>'+extra[s][i][j]+'</p></details>'
const guides=[
['Nền tảng Linux và các công cụ','pwd cho biết thư mục hiện tại. ls -la liệt kê cả tệp ẩn. cat đọc tệp. grep lọc dòng. Dấu | nối đầu ra với đầu vào, > ghi đè tệp. Trong Bash, Ctrl+C ngắt lệnh đang chạy. Trên máy node, systemctl xem dịch vụ, journalctl đọc nhật ký.','kubectl hỏi API của cụm. crictl hỏi runtime tại một máy. kubeadm khởi tạo và bảo trì. kubelet liên tục bảo đảm Pod được giao đang chạy. Docker Desktop cung cấp môi trường Linux cho lab. Kind và Minikube có thể tạo cụm thử riêng. K3s là bản phân phối dùng cho 21 bài cơ bản.'],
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
 '<div class="roadStats"><b id="lessonsCount"></b><span>'+k.done.length+'/21 K3s · '+(m?m.done.length:'–')+'/13 kubeadm đạt</span><span id="faultScore"></span></div>'+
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
  for(let i=0;i<(multi?13:21);i++){cache[i]={};persist(i)}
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
