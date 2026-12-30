# KubeLab • 12 bài chuyên sâu

Mở **Mo Lab Nang Cao.cmd** trên Windows có Node.js và Docker Desktop chạy Linux containers (amd64). Lần đầu cần mạng để tải image và thư viện. Trang chỉ lắng nghe ở 127.0.0.1 cổng 8873. Mở lại bằng tệp CMD nếu trình duyệt hết phiên.

## Cách học

- Bắt đầu với bài 010 để sao lưu, tiếp đến 011 để tập phục hồi ngoại tuyến và 012 để phục hồi cả cụm. Bài 012 giả định một thành viên etcd, không dùng nguyên quy trình này cho cụm HA.
- Bài 004–006 luyện phân biệt lỗi client CRI, systemd và cấu hình containerd. Bài 007–009 lần lượt xử lý lỗi scheduler, controller manager và API server.
- Bài 001–003 thực hành Gateway API với Traefik và nginx trong namespace default. Địa chỉ 127.0.0.1 trong lệnh curl là loopback bên trong node lab.
- Chọn bài rồi bấm Dựng bài. Chọn tên từng bước để mở hoặc đóng gợi ý. Tự gõ trong terminal, dùng Ctrl+C để ngắt lệnh đang chạy. Với đoạn nhiều dòng có EOF, gõ từng dòng rồi kết thúc bằng EOF đứng riêng.
- Mỗi tiêu chí chiếm 1/3 điểm. Sau Enter, trang kiểm tra lại trong tối đa 95 giây để chờ các tiến trình khởi động. Nếu cần chờ lâu hơn, nhấn Enter hoặc Kiểm tra. Dấu đã từng đạt vẫn giữ khi điểm lần hiện tại giảm.
- Chỉ một bài nâng cao hoạt động tại một thời điểm. Reset bài dựng lại node từ đầu. Dọn bài xóa node và volume tạm để giải phóng RAM. Điểm hoàn thành lưu riêng trong .state/rescue.json.

## Phạm vi thực hành

Node cka-rescue dùng kubeadm trong container Docker đặc quyền, mạng nội bộ riêng, không gắn thư mục máy tính. Chỉ chạy các lệnh quản trị tin cậy. Đây không phải máy ảo cách ly an toàn cho mã độc. Không nhập khóa hay dữ liệu thật. Các lab này dùng tài nguyên Docker Desktop chung với các cụm khác.

## Tài liệu
- [etcd disaster recovery](https://etcd.io/docs/v3.6/op-guide/recovery/)
- [Quản lý etcd trên Kubernetes](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/)
- [Gateway API](https://gateway-api.sigs.k8s.io/guides/getting-started/introduction/)
- [crictl](https://kubernetes.io/docs/tasks/debug/debug-cluster/crictl/)
