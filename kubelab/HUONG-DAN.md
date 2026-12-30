# KubeLab · Lộ trình CKA trên Windows

## Học theo lộ trình 6 tuần

Khi chấm đạt, bài lab có dấu ✓. Lộ trình tự tích buổi học khi đủ các lab và câu chẩn đoán của buổi. Một bài đã đạt được tính cho các buổi sử dụng lại bài đó. Buổi thi thử tính khi đã nộp bài, buổi chữa bài tính khi mở chi tiết kết quả. Dấu tự đánh dấu được phân biệt với kết quả chấm. Tuần có đủ năm buổi sẽ hiện ✓.

Nhấp đúp **Mo Lo Trinh CKA.cmd** để mở lịch học. Trong K3s và kubeadm, bấm **6 tuần** để quay lại lịch. Mỗi tuần gồm năm buổi. Bấm tên bài trong buổi để mở đúng lab. Khi cụm kubeadm đang dừng, bấm **Mở cụm thực hành** hoặc **Tiếp tục học** trước.

| Tuần | Mục tiêu cuối tuần |
| --- | --- |
| 1 | Giải thích đường đi của lệnh, dựng cụm ba node với kubeadm và xác nhận mạng hoạt động |
| 2 | Lần theo Deployment tới Pod, dự đoán nơi Pod chạy và tính ngân sách gián đoạn |
| 3 | Kiểm tra đường đi DNS → Service → Pod, đọc quy tắc mạng và nối PVC với thư mục |
| 4 | Giới hạn quyền, đọc cấu hình đã dựng, bảo trì worker và kiểm tra kết nối liên node |
| 5 | Chọn phép kiểm tra cho 10 tình huống, đọc nhật ký node và sửa selector Service |
| 6 | Luyện tốc độ, làm đề tự soạn 17 nhiệm vụ trong 120 phút và xem lại lịch sử |

Mỗi buổi thường dành 15 phút hiểu cơ chế và 35 phút thực hành. Đầu tiên đọc phần giải thích và tự trả lời **Thử đoán** trước khi mở đáp án. Đọc **Giải nghĩa lệnh** nếu chưa hiểu cờ hoặc trường YAML. Lệnh mẫu mặc định được ẩn. Bấm **Gợi ý** ngay dưới yêu cầu của từng bước để xem lệnh và giải nghĩa. Bấm **Ẩn gợi ý** để thu lại. Mốc chương, bài và phút giây dùng để tìm đoạn liên quan trong khóa Certified Kubernetes Administrator with Practice Tests. Nội dung tiếng Việt được biên soạn cho môi trường lab này.

Các ô buổi học và lựa chọn chẩn đoán lưu trong bộ nhớ trình duyệt tại địa chỉ cục bộ. Điểm lab dựa trên kiểm tra ở máy chủ. Một buổi có thể dùng lại bài đã học. Chỉ quan sát trạng thái nếu tài nguyên đã tồn tại. Tránh chạy lại init, join hoặc khởi tạo lại cụm để ôn lý thuyết.

Các phần HA, snapshot và khôi phục etcd, nâng cấp Kubernetes, Gateway API và Operator là nội dung đọc thêm. Không thao tác phá hủy hoặc nâng cấp cụm đang dùng. Đối chiếu [đề cương CKA](https://www.cncf.io/training/certification/cka/) khi lên lịch thi.

## Tự tích từng bước

Tự gõ lệnh trong Bash rồi nhấn Enter. Khi luyện tập, terminal chỉ nhận dán lệnh kubeadm join ở bài 05 trên worker. Thi thử vẫn cho phép dán. Khi Bash kết thúc thành công, bộ đếm cập nhật theo từng lệnh trong bước trên đúng máy. Một khối YAML dùng EOF tính là một lệnh. Dấu ✓ xác nhận đủ lệnh mẫu đã chạy thành công. Bộ nhận dạng hỗ trợ bí danh k và một số cách viết tương đương. Kết quả lệnh tìm kiếm có thể rỗng dù mã thoát bằng 0.

K3s tự kiểm tra sau khi đủ bước và bạn đã chọn câu trả lời nhanh. kubeadm tự kiểm tra khi đủ bước. Điểm cả bài vẫn theo tài nguyên thực tế. Nếu dùng cách giải khác hoặc tài nguyên chưa Ready, có thể kiểm tra lại bằng nút chấm. Dấu từng bước lưu trên trình duyệt này. Các lệnh ở phiên cũ trước khi cài tính năng không được truy ngược. Khi đang làm bài, chờ lệnh hoàn thành rồi mới chuyển bài.

## Vào học

1. Trên máy đã cài sẵn, nhấp đúp **Mo CKA Lab.cmd**. Giữ Docker Desktop hoạt động. Trình duyệt mặc định mở một phiên cục bộ ở cổng 8871. Nếu hiện yêu cầu đăng nhập khi vào địa chỉ trực tiếp, mở bằng tệp này để nhận phiên mới.
2. Bấm **Cài đặt từ đầu** để hiểu môi trường. Dùng PowerShell cho lệnh cài đặt Windows, terminal Bash của KubeLab cho các bước trong bài.
3. Đọc mục tiêu, mở khung giải nghĩa màu xanh, tự gõ lệnh và nhấn Enter. Sau mỗi lệnh, chờ dấu nhắc mới. Nếu đang mở Vim hoặc Nano, hãy thoát trình soạn thảo trước khi nhập lệnh Bash mới.
4. So sánh đầu ra với mô tả. Làm mục **Tự thử** rồi đưa tài nguyên về trạng thái được yêu cầu. Chọn một phương án ở cuối bài để tự kiểm tra khi đã đủ các bước. Đủ cả hai điều kiện thì bài được đánh dấu hoàn thành.
5. Học tiếp bằng **Bài tiếp**. Các bài dùng chung tài nguyên trong cka-study. Đặc biệt, làm bài 5 trước 6 và 20, bài 6 trước 15 và 16.

## Tự cài trên máy Windows khác

- Dùng máy riêng có ảo hóa, Windows 10/11 tương thích Docker Desktop, RAM trống đủ cho WSL và cụm K3s. Nên dành tối thiểu 6 GB cho Docker và 12 GB ổ trống.
- Trong PowerShell quản trị, chạy `wsl --status`. Nếu chưa cài, dùng `wsl --install`, khởi động lại và thực hiện thiết lập WSL. Dùng `wsl --update` và `wsl -l -v` để kiểm tra WSL 2.
- Cài [Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/) với Linux containers và WSL 2. Mở Docker Desktop. Kiểm tra `docker --context desktop-linux version` có cả Client và Server. Không cần bật cụm Kubernetes tích hợp.
- Cài [Node.js 24 LTS](https://nodejs.org/en/download), đóng mở lại PowerShell rồi chạy `node -v` và `npm.cmd -v`.
- Giải nén toàn bộ gói vào một thư mục có quyền ghi. Chỉ chạy một bản trên mỗi máy. Mở **Mo CKA Lab.cmd**. Lần đầu cần Internet để tải các gói và image. Nếu gặp lỗi, xem .state/errors.log hoặc chạy lại sau khi Docker đã sẵn sàng.
- Để tự chạy từng giai đoạn, vào thư mục nguồn bằng PowerShell trên máy mới, thực hiện lần lượt

```powershell
npm.cmd ci --omit=dev --ignore-scripts
docker --context desktop-linux build -t cka-terminal:local terminal
node engine.mjs
docker --context desktop-linux exec cka-control kubectl get nodes
& ".\Mo CKA Lab.cmd"
```

Bước build dựng hệ điều hành terminal cùng kubectl, Helm, Bash, Vim và Nano. engine.mjs tạo cụm K3s v1.37, chờ node Ready, tạo namespace học và cấp quyền cho tài khoản candidate. Trình mở khởi chạy trang web. Không chạy lại node engine.mjs trong lúc học.

## Gợi ý học 7 buổi

| Buổi | Bài | Tự kiểm chứng |
|---|---|---|
| 1 | 01–04 | Phân biệt máy, node, Pod và container. Tạo Pod bằng lệnh và YAML. |
| 2 | 05–07 | Xóa một Pod con rồi quan sát Deployment phục hồi. Giải thích cổng Service và targetPort. |
| 3 | 08–11 | Tìm log, truyền cấu hình, rollback và khôi phục ConfigMap. |
| 4 | 12–14 | Gắn quyền đọc, giới hạn mạng, cấp và gắn PVC. |
| 5 | 15–17 | Tra DNS, đọc Ingress, trình bày thứ tự dựng cụm kubeadm. |
| 6 | 18–21 | Render chart, áp dụng kustomization, tìm selector sai và trích xuất JSONPath. |
| 7 | Thi thử | Làm 17 nhiệm vụ trong 120 phút rồi mở Lịch sử để xem từng tiêu chí. |

Nếu có thể, làm lại lần hai bằng cách gõ lệnh từ trí nhớ. Khi gặp lỗi, đọc Events bằng `kubectl describe` trước khi sửa. Nếu tài nguyên đã tồn tại, kiểm tra bằng `kubectl get` rồi tiếp tục. Bấm **Học lại từ đầu** chỉ khi muốn xóa tài nguyên, tệp terminal và tiến độ của phần học.

## Dữ liệu và giới hạn

- Học và thi ở hai namespace khác nhau, chỉ trong cụm riêng. Điểm thi và tiến độ nằm trong .state/progress.json. Không chia sẻ thư mục .state, không nhập khóa hay dữ liệu thật vào terminal. Video và tiến độ VLC tách biệt.
- Ứng dụng chỉ dành cho người dùng tin cậy trên máy này. K3s chạy trong container đặc quyền của Docker Desktop. Terminal chạy với người dùng không phải root và quyền quản lý namespace. Không công khai cổng 8871, không dùng với người lạ.
- Khóa học rút gọn theo mục lục video và phụ đề mẫu. Nội dung tự soạn. Bài 17 chấm kế hoạch cài, bài Ingress và NetworkPolicy kiểm tra cấu hình. Cụm một node không mô phỏng đầy đủ HA, nâng cấp nhiều máy, khôi phục etcd hoặc thao tác quản trị node.
- Đề thi thử dùng bài tự soạn và thang điểm theo tiêu chí. Mốc luyện tập là 66/100. Đồng hồ chạy cả khi đóng tab. Nếu máy hoặc Docker tắt lúc hết giờ, ứng dụng sẽ chấm trạng thái còn lại khi kết nối trở lại. Để kết quả sát nhất hãy giữ máy hoạt động.
- Sau thời gian dài, nếu kubectl báo Unauthorized, dùng **Tam dung CKA Lab.cmd** rồi **Mo CKA Lab.cmd** để cấp lại thông tin truy cập. Đừng xóa Docker volumes nếu cần giữ bài.
- Đóng tab không dừng Docker. Sau khi nộp bài, nhấp đúp **Tam dung CKA Lab.cmd** để dừng riêng máy chủ và các container của KubeLab. Mở **Mo CKA Lab.cmd** để học tiếp.

## Tài liệu

- [Kubernetes Basics](https://kubernetes.io/docs/tutorials/kubernetes-basics/)
- [Cài kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/)
- [Khởi tạo cụm nhiều máy](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/)
- [Phạm vi thi CKA](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/)
- [Thời lượng và ngưỡng đạt](https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks)
## Thực hành kubeadm trên ba node

Nhấp đúp **Mo Lab kubeadm.cmd** hoặc vào tab **kubeadm** trong KubeLab. Nút **Mở cụm thực hành** chuẩn bị ba node. Lần đầu có thể mất vài phút để tải image và nạp bộ cài. Thời gian này không tính vào thi thử.

### Môi trường

| Node Docker | IP nội bộ | Mục đích |
| --- | --- | --- |
| kadm-cp | 172.29.244.10 | API server, etcd, controller và scheduler |
| kadm-w1 | 172.29.244.11 | Worker blue, thực hành bảo trì |
| kadm-w2 | 172.29.244.12 | Worker green, nhận Pod thay thế |

Ba container Linux dùng chung kernel Docker Desktop. Chúng chạy systemd, containerd và kubelet riêng, có ổ Docker cho /var. Không gắn thư mục Windows, không công khai cổng của cụm. KubeLab dành cho máy cá nhân tin cậy. Terminal là root trong container đặc quyền. Không đưa website ra Internet, không nhập thông tin bí mật từ bên ngoài và không chạy thử lệnh không rõ tác dụng.

Bộ cài Linux và containerd đã chuẩn bị sẵn. Lab 01 tự kiểm tra tổng kiểm và cài các binary Kubernetes v1.37.0 từ /opt/cka vào /usr/bin. Kubeadm dựng cụm thật với API endpoint của kadm-cp, mạng Pod 10.244.0.0/16 và mạng Service 10.108.0.0/16. Không sao chép cấu hình cgroup, swap hoặc IP này sang máy khác. Cần Docker Desktop chạy Linux containers x86-64, dùng context desktop-linux. Nên dành tối thiểu 8 GB RAM cho Docker khi sử dụng cả hai cụm, cùng 15 GB trống cho image và volume. Mạng 172.29.244.0/24 phải chưa được dùng.

### Các mốc cần chấm

- 01–05 · Tự cài công cụ, viết cấu hình, init, cài CNI Kindnet, tạo token và join hai worker. Chỉ dùng lệnh join mới được tạo ở bài 05, không dùng chuỗi minh họa withheld sau init. Token có hạn 30 phút. Đừng gửi token hoặc admin.conf cho ai. Nếu token hết hạn, tạo lại với kubeadm token create --ttl 30m --print-join-command.
- 06–08 · Gắn nhãn, trải bốn Pod Nginx và thiết lập PodDisruptionBudget.
- 09–11 · Cordon, drain, khởi động lại kubelet, uncordon và rollout. **Chờ bài 10 tự chấm xong trước khi restart kubelet.** Hệ thống so sánh mã phiên dịch vụ thực với mốc drain thành công.
- 12–13 · Taint, toleration và kiểm tra HTTP từ Pod BusyBox sang Nginx qua Service và qua IP đích ở node khác. Nếu reserved đã chạy quá 24 giờ, kiểm tra lại trạng thái bằng kubectl get pods.

Chờ hệ thống chấm xong trước khi chuyển bài. Một số điều kiện thay đổi ở bài sau, ví dụ uncordon sẽ bỏ trạng thái SchedulingDisabled. Ứng dụng lưu mốc đã vượt qua tại .state/multi.json, tách riêng tiến độ học và điểm thi cũ. Chuyển giữa ba terminal không đóng lệnh đang chạy. Chờ dấu # quay lại trước khi gửi lệnh kế tiếp, kể cả khi phải chờ vài phút.

### Dừng, mở lại và xử lý sự cố

- **Tạm dừng cụm** dừng riêng ba node để giảm RAM. Sau khi mở lại, chờ kubelet và mạng sẵn sàng. Dữ liệu được giữ nguyên. Chỉ đóng tab sẽ không dừng Docker.
- **Dựng lại ba node** cần xác nhận và xóa toàn bộ ba node cùng dữ liệu kubeadm của bạn. Chỉ dùng khi muốn học lại từ đầu. Không xóa cụm K3s.
- **Tam dung CKA Lab.cmd** dừng cả ứng dụng và hai môi trường sau khi đã nộp thi. Nếu mở lại bằng địa chỉ trực tiếp bị thiếu phiên, hãy dùng tệp mở tương ứng.
- Nếu dừng giữa init hoặc join, xem journalctl -u kubelet -n 30 --no-pager và crictl ps -a ngay trên đúng node. Nếu API đã hoạt động, xem kubectl get pods -A -o wide ở control plane. Sau init, NotReady có thể là bình thường trước khi cài CNI.
- Xem thêm [kubeadm init](https://kubernetes.io/docs/reference/setup-tools/kubeadm/kubeadm-init/) và [drain](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_drain/).

## 100 bài thực hành bổ sung

Mở **Mo 100 Lab CKA.cmd** hoặc chọn **100 lab** trong KubeLab. Chọn chủ đề, đọc đề rồi bấm **Dựng bài**. Các bài dùng chung namespace cka-drills trên K3s. Hệ thống chỉ mở một bài tại một thời điểm. Khi bạn xác nhận đổi bài, làm lại hoặc dọn, namespace và tệp trong terminal của khu vực này được dựng lại. Không lưu dữ liệu cá nhân trong đó. Không dùng đồng thời hai tab để sửa bài.

Tự gõ lệnh hoặc soạn tệp bằng vi. Sau Enter, bộ chấm đọc cấu hình trên API. Nếu thao tác mất nhiều thời gian, chờ terminal trả về rồi bấm **Kiểm tra**. Điểm đạt được lưu tại .state/drills.json. Mở Gợi ý khi bí rồi xem lời giải sau khi làm. Bài kiểm tra các trường manifest, không bảo đảm ứng dụng chạy khỏe hoặc có thể truy cập từ bên ngoài. Một số cấu hình tương đương với thứ tự danh sách khác có thể cần viết lại theo đề.

Mỗi thư mục drills/001 đến drills/100 có prepare.sh, question.md, solution.yaml, verify.sh và cleanup.sh. Nếu làm thủ công, dùng Bash có jq và kubectl trong context cka-drills dành riêng cho lab. Đọc đề, chạy bash prepare.sh, thực hành, chạy bash verify.sh rồi bash cleanup.sh. Mã thoát 0 và PASS nghĩa là đạt. Dọn thủ công chỉ xóa các tên tài nguyên đã định nghĩa trong bài. Không chạy tập lệnh dọn trên cụm dùng chung. Bộ đề do KubeLab biên soạn, không phải đề thi chính thức.

File make-bank.py dùng PyYAML để tái tạo dữ liệu khi chỉnh nội dung. Không cần Python để mở bộ đã đóng gói.
