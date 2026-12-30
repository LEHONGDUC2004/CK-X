# Xem lý thuyết khi làm lab

## Google Drive trực tuyến

Mở **Video → Google Drive** trong K3s hoặc kubeadm. Bạn chỉ cần trình duyệt và quyền xem video. Khi gặp lỗi trình phát nhúng, bấm **Mở trên Drive** để kiểm tra quyền bằng tài khoản Google của bạn. Không nhập mật khẩu Google vào KubeLab.

Dùng **Đánh dấu đã học** để lưu tiến độ. Khung Drive không báo vị trí phát về KubeLab. Hãy tua thủ công tới thời điểm ghi ở mục thực hành. Ghi chú và trạng thái hoàn thành lưu theo mã bài trong trình duyệt.

Danh mục dùng `kubelab/cka-drive.json`. Để thay danh mục riêng, sao chép tệp vào `kubelab/.state/cka-drive.json`, thay các trường `driveId` bằng mã video của bạn và tải lại trang. Chỉ dùng ID nằm giữa `/file/d/` và `/view`. Không cần thêm token hoặc mật khẩu. Giữ mã chương và bài khớp với các mốc trong `public/notes.js`.

## Trình phát trên máy

Trong K3s hoặc kubeadm, bấm **Video** để mở thư viện và xem tiếp bài gần nhất. Bấm mốc trên thẻ lý thuyết hoặc trong **6 tuần** để đi thẳng tới đoạn tương ứng. Tìm bài theo mã, tên hoặc chương ở cột trái. Khi phát hết bài, KubeLab tự đánh dấu đã học. Bạn cũng có thể tự đánh dấu hoặc bỏ dấu.

Ghi chú ở cột phải tự lưu theo từng video trong trình duyệt. Bấm dấu cộng để chèn mốc thời gian, rồi bấm mốc bên dưới ghi chú để xem lại đoạn đó. Trong **Thực hành liên quan**, bấm mốc để tua hoặc **Mở lab** để chuyển sang terminal. **Trở về lab** đưa bạn về bài đang làm.

Trình phát ưu tiên phụ đề tiếng Việt khi có. Đổi ngôn ngữ hoặc tắt phụ đề bằng trình đơn của video. Vị trí xem lưu trong trình duyệt theo từng video, tách khỏi điểm lab. Khi đổi lab, video đóng lại. Thư viện không phục vụ video trong lúc thi thử.

## Kết nối khóa học riêng

Video và phụ đề không đi kèm mã nguồn. Dùng thư mục khóa học mà bạn có quyền sử dụng. Nếu dùng Google Drive, mở Drive trước khi vào bài. Khi tua, Drive có thể cần tải thêm dữ liệu về máy.

1. Trong thư mục chứa `server.mjs`, tạo thư mục `.state` nếu chưa có.
2. Tạo `.state/video-root.txt` dạng UTF-8, ghi một dòng là đường dẫn tuyệt đối đến thư mục khóa học. Ví dụ `D:\Courses\CKA`. Chỉ trỏ đến thư mục video dành cho KubeLab.
3. Giữ cấu trúc như dưới đây và mở lại KubeLab sau khi đổi thư mục hay thêm video.

```text
07. Security/
  16. KubeConfig.mp4
  16. KubeConfig_vi.srt
  16. KubeConfig_en.srt
```

Mã 07.16 chỉ chương 07, bài 16. Nếu khóa học của bạn đánh số khác, hãy sửa các mốc trong `public/notes.js`. Không chia sẻ thư mục `.state` vì có khóa phiên và tiến độ.
