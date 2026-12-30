<div align="center">

# CKA Practice Vietnam 🇻🇳

**6 tuần lý thuyết · 146 lab KubeLab · 6 đề CK-X · 108 câu thi thử**

Học theo lộ trình tiếng Việt, xem video từ thư viện cá nhân, thực hành trên cụm Kubernetes và xem lại từng điểm đã mất khi thi thử.

[**Tải mã nguồn**](https://github.com/LEHONGDUC2004/CK-X/archive/refs/heads/main.zip) · [**146 lab**](#kubelab) · [**Video**](#video) · [**Lộ trình**](#lo-trinh) · [**Cài đặt**](#cai-dat) · [**Làm bài**](#lam-bai) · [**Xem điểm**](#xem-diem) · [**Xử lý lỗi**](#xu-ly-loi) · [English](README.upstream.md)

</div>

> Bản tùy chỉnh của [minhhuan-sen/CK-X](https://github.com/minhhuan-sen/CK-X), dựa trên [CK-X Simulator của Sailor.sh](https://github.com/sailor-sh/CK-X). Dự án độc lập dành cho việc tự học. Các đề mô phỏng được tạo với sự hỗ trợ của AI, không phải đề chính thức của CNCF, Linux Foundation hay PSI.

## Bắt đầu nhanh trên Windows

1. Cài [Docker Desktop](https://www.docker.com/products/docker-desktop/) với WSL 2 và Linux containers (amd64), cùng [Node.js 24 LTS](https://nodejs.org/en/download). Kiểm tra tài nguyên và lưu ý an toàn ở [phần cài đặt](#cai-dat).
2. [Tải một tệp ZIP](https://github.com/LEHONGDUC2004/CK-X/archive/refs/heads/main.zip) rồi giải nén vào thư mục ngắn như `C:\Labs\CK-X`. Giữ nguyên thư mục `kubelab` bên trong.
3. Mở Docker Desktop rồi nhấp đúp **Mo CK-X va KubeLab.cmd**. Lần đầu cần Internet để dựng image và tải thư viện. Trình duyệt mặc định sẽ mở danh mục. Nếu terminal chưa sẵn sàng, đợi K3s khởi động.
4. Chọn **Học 6 tuần**, **146 lab thực hành** hoặc **Thi thử**. Những lần sau, dùng lại cùng tệp CMD để khởi động và nhận phiên terminal mới.

> Một lần tải mã nguồn đã có cả ba phần. Các image Docker, gói npm và tài nguyên dùng khi dựng cụm vẫn cần tải từ Internet. Trình khởi động KubeLab hỗ trợ Windows với Docker context `desktop-linux`. Các lệnh Compose bên dưới chỉ chạy phần web CK-X, lý thuyết và thi thử.

<a id="kubelab"></a>
## 146 lab KubeLab

Mở [danh mục lab](http://127.0.0.1:30080/labs.html) trong cùng trình duyệt sau khi chạy tệp CMD. Lọc theo nhóm, tên, chủ đề hoặc mã như `d42`. Trong trang học, chọn **Mở lab tương ứng** để luyện ngay kiến thức đang đọc.

| Nhóm | Số bài | Nội dung | Cổng |
|---|---:|---|---:|
| K3s | 21 | Làm quen kubectl, YAML, workload, mạng, lưu trữ | 8871 |
| kubeadm | 13 | Dựng control plane, ghép hai worker và bảo trì node | 8871 |
| Theo chủ đề | 100 | Tạo và sửa tài nguyên, đối chiếu kết quả trên cụm | 8871 |
| Chuyên sâu | 12 | etcd, Control Plane, Gateway API và containerd | 8873 |

- **Luyện tập** · Gõ lệnh thủ công trong terminal. Mở gợi ý khi cần. Chấm điểm lab và dấu đã đọc lý thuyết được lưu riêng.
- **Đổi bài** · Với nhóm 100 bài và 12 bài chuyên sâu, chọn **Dựng bài** sau khi xem đề. Reset sẽ xóa dữ liệu tạm trong môi trường tương ứng. Không dùng cụm thật hoặc thông tin đăng nhập cá nhân để làm lab.
- **Tiết kiệm RAM** · Dọn bài chuyên sâu, tạm dừng cụm kubeadm và chạy `kubelab/Tam dung CKA Lab.cmd` trước khi thi nhiều cụm. Kết thúc phiên CK-X trước khi chạy `Dung CK-X.cmd`.
- **Dữ liệu cá nhân** · Giữ riêng `kubelab/.state/` và `exam-reports/`. Không chia sẻ URL khởi động có khóa phiên. Nếu đổi trình duyệt hoặc hết phiên, chạy lại tệp CMD bằng trình duyệt mặc định.
- **Cập nhật bản cũ** · Sau khi lưu bài và kết thúc phiên, chạy `docker compose up -d --build --no-deps webapp` rồi `docker compose restart nginx` để tải giao diện mới. Không chạy hai bản KubeLab cùng lúc trên cùng các cổng.

[Hướng dẫn KubeLab](kubelab/HUONG-DAN.md) · [12 bài chuyên sâu](kubelab/LAB-NANG-CAO.md) · [Mã nguồn các bài theo chủ đề](kubelab/drills)

<a id="video"></a>
## Học bằng video trong KubeLab

Mở một bài **K3s** hoặc **kubeadm**, rồi chọn **Video** trên thanh menu để xem tiếp bài gần nhất. Để học đúng phần lý thuyết của lab đang làm, bấm mốc thời gian trên thẻ lý thuyết. Cả 21 lab K3s và 13 lab kubeadm đều có mốc video.

| Khu vực | Bạn có thể làm gì? |
| --- | --- |
| Danh sách chương | Tìm bài theo tên hoặc mã, xem tiến độ và đánh dấu bài đã học. Khi video phát hết, KubeLab tự đánh dấu hoàn thành. |
| Trình phát | Chuyển bài, đổi tốc độ từ 0,75× đến 2× và chọn phụ đề Việt hoặc Anh nếu có. |
| Ghi chú và thực hành | Chèn mốc thời gian vào ghi chú, bấm mốc để xem lại hoặc chọn **Mở lab** để chuyển sang terminal. |

**Kết nối thư viện cá nhân** *(tùy chọn)*

1. Chuẩn bị thư mục khóa học có các thư mục chương. Ví dụ, tệp video nằm tại `D:\Courses\CKA\07. Security\16. KubeConfig.mp4`. Đặt phụ đề `16. KubeConfig_vi.srt` và `16. KubeConfig_en.srt` cạnh video nếu có.
2. Tạo `kubelab/.state/video-root.txt` và ghi đường dẫn thư mục gốc trên một dòng, ví dụ `D:\Courses\CKA`. Nếu dùng Google Drive, mở Drive trên máy trước khi vào học.
3. Khởi động lại KubeLab. Mở **Video** và tìm `07.16` để kiểm tra ví dụ trên. Nếu thư viện dùng cách đánh số khác, xem [hướng dẫn sửa mốc video](kubelab/VIDEO.md).

> GitHub chỉ chứa trình phát và mốc bài học. Bạn tự kết nối video và phụ đề có quyền sử dụng. Các bài lab và đề thi thử vẫn chạy khi chưa có video. Ghi chú, vị trí xem và tiến độ video lưu trong trình duyệt trên máy đang học. Đừng chia sẻ thư mục `kubelab/.state/`.

<a id="lo-trinh"></a>
## Học CKA bằng tiếng Việt

Sau khi [cài đặt](#cai-dat), chọn **Học CKA · 6 tuần** cạnh **START EXAM** hoặc mở [trang học trên máy](http://127.0.0.1:30080/learn.html). Bạn có thể đọc bài khi chưa mở phiên thi. Mỗi tuần có 5 buổi, kèm câu hỏi tự kiểm tra và phần giải nghĩa lệnh có thể mở từng bước.

| Tuần | Nội dung | Mục tiêu cuối tuần |
|:---:|---|---|
| 1 | Kiến trúc và kubeadm | Giải thích đường đi của yêu cầu tạo Pod và cách worker gia nhập cụm |
| 2 | Workload và lập lịch | Phân tích vì sao Pod được đặt lên một node cụ thể |
| 3 | Mạng và lưu trữ | Lần theo kết nối từ Service đến Pod và kiểm tra PVC |
| 4 | Quyền và bảo trì | Kiểm tra RBAC và lập kế hoạch bảo trì node |
| 5 | Chẩn đoán sự cố | Chọn phép kiểm tra phù hợp trong 10 tình huống lỗi |
| 6 | Thi thử và chữa bài | Làm đề có giới hạn thời gian và ôn lại điểm yếu từ báo cáo |

Đánh dấu **Đã học xong** để lưu tiến độ trên trình duyệt. Trang sẽ nhớ buổi đang đọc khi bạn quay lại. Điểm thi được chấm riêng theo 269 tiêu chí của CK-X.

> Các ví dụ lệnh dùng tên máy và tệp của KubeLab. KubeLab và các cụm thi CK-X chạy riêng. Khi thi, dùng đúng máy SSH và namespace trong đề. Không chạy lệnh dựng lại cụm trên máy thi.

## Chọn đề phù hợp

Giao diện mở sẵn danh mục **CKA**. Đề bài và tên các nút giữ nguyên tiếng Anh. Hãy thử đề 001 trước để làm quen với việc chuyển máy, sau đó dùng đề 005 và 006 để luyện phân bổ thời gian.

| Đề | Số câu | Tiêu chí chấm | Điểm tối đa | Độ khó |
|:---|---:|---:|---:|:---|
| CKA-001 | 16 | 43 | 100 | Khó |
| CKA-002 | 16 | 35 | 100 | Khó |
| CKA-003 | 16 | 38 | 100 | Khó |
| CKA-004 | 18 | 51 | 100 | Khó |
| CKA-005 | 20 | 52 | 100 | Rất khó |
| CKA-006 | 20 | 50 | 100 | Rất khó |

<a id="cai-dat"></a>
## 1. Cài đặt và yêu cầu tài nguyên

Chuẩn bị [Docker Desktop](https://www.docker.com/products/docker-desktop/) với Linux containers hoặc Docker Engine kèm Compose v2. Trên Windows, bật WSL 2. Mỗi đề CKA dựng **3 cụm Kubernetes**. Dự án gốc khuyến nghị 6–8 lõi CPU, RAM 16 GB và 40 GB ổ đĩa trống cho môi trường nhiều cụm. Cần Internet để tải image và chart.

> [!WARNING]
> Chỉ chạy trên máy thực hành đáng tin cậy. Một số container có đặc quyền và dịch vụ reset dùng Docker socket. Giữ cổng 30080 trên loopback. Không chuyển tiếp cổng ra Internet hoặc nhập thông tin đăng nhập thật vào lab.

**Chạy riêng CK-X bằng Compose** — bỏ qua bước này nếu đã dùng trình khởi động trọn bộ. Mở terminal trong thư mục có `docker-compose.yaml` và chạy lần lượt các lệnh sau.

```sh
docker compose build webapp facilitator remote-desktop remote-terminal jumphost resetter nginx k8s-api-server
docker compose pull redis registry-cache registry-cache-k8s
docker compose up -d --no-build --pull never
docker compose ps
```

Khi các dịch vụ khởi động xong, mở **[http://127.0.0.1:30080](http://127.0.0.1:30080/)**. Lần đầu có thể mất nhiều phút để tải và dựng image.

| Thao tác sau khi cài | Windows với Docker Desktop | Terminal |
|---|---|---|
| Mở lại | Nhấp đúp **Mo Thi Thu CKA.cmd** | `docker compose up -d --no-build --pull never --no-recreate` |
| Dừng sau khi kết thúc phiên | Nhấp đúp **Dung CK-X.cmd** | `docker compose stop` |

<a id="lam-bai"></a>
## 2. Làm bài trên đúng cụm

Chọn **START EXAM → CKA → đề muốn luyện → START EXAM**. Đợi hệ thống dựng cụm. Trong mỗi câu, đọc dòng **Use** trước khi gõ lệnh. Mỗi máy SSH trỏ đến một cụm riêng.

| Lệnh từ terminal chính | Cụm đích | Số worker |
|---|---|---:|
| `ssh ckad9999` | cluster1 | 2 |
| `ssh ckad9988` | cluster2 | 1 |
| `ssh ckad9977` | cluster3 | 1 |

Ví dụ, nếu đề yêu cầu thao tác trên `ckad9999`, hãy kiểm tra cụm và namespace trước khi sửa tài nguyên.

```sh
ssh ckad9999
kubectl config current-context
kubectl get nodes
kubectl get namespaces
```

Dùng `exit` để quay lại terminal chính khi đổi máy. Tên máy bắt đầu bằng `ckad` vẫn dùng cho đề CKA.

<a id="xem-diem"></a>
## 3. Xem điểm và luyện lại

Chọn **End Exam** để chấm bài. Xem các tiêu chí chưa đạt trước khi đọc lời giải. Khi kết thúc hẳn phiên bằng **Terminate**, hệ thống lưu báo cáo rồi dọn cụm và đặt lại máy thực hành.

- Mở `exam-reports/<phiên>/REPORT.md` để xem điểm, thời gian và câu cần làm lại.
- Đối chiếu lệnh đã gõ trong `servers/<máy>/commands.txt` với trạng thái tài nguyên của từng cụm.
- Giữ thư mục báo cáo ở máy cá nhân. Nội dung có thể gồm lịch sử lệnh, log và dữ liệu riêng. Git đã bỏ qua các báo cáo này.

<a id="xu-ly-loi"></a>
## 4. Xử lý lỗi

| Hiện tượng | Kiểm tra |
|---|---|
| Không mở được trang | Chạy `docker compose ps`, kiểm tra nginx và cổng 30080. |
| Đề dừng lâu ở PREPARING | Chạy `docker compose logs --tail=80 facilitator k8s-api-server`. Kiểm tra mạng, RAM dành cho Docker và dung lượng đĩa. |
| Máy chậm khi mở đề | Dừng các lab khác sau khi đã lưu công việc. Kiểm tra mức dùng RAM bằng `docker stats`. |
| Có tài nguyên nhưng bị trừ điểm | Đối chiếu máy SSH, namespace, tên tài nguyên và từng tiêu chí trong báo cáo. |

Xem thêm [hướng dẫn triển khai](scripts/COMPOSE-DEPLOY.md) và [cách viết lab](docs/how-to-add-new-labs.md).

## Nguồn và giấy phép

Bản Việt Nam bổ sung [146 lab KubeLab](kubelab), tích hợp [lộ trình học](app/public/cka-study.json), bổ sung tệp mở/dừng trên Windows, chọn CKA mặc định, dùng tên image cục bộ và tắt gửi thống kê của facilitator. Nội dung đề được giữ từ kho nguồn.

- **Nền tảng** · [Sailor.sh](https://github.com/sailor-sh/CK-X) · [Business Source License 1.1](LICENSE). Giữ nguyên giấy phép, thương hiệu và thông báo bản quyền. Giấy phép giới hạn việc cung cấp dịch vụ hosted/managed và sử dụng thương mại.
- **Bộ đề và bản tùy chỉnh nguồn** · [minhhuan-sen/CK-X](https://github.com/minhhuan-sen/CK-X). Xem [README nguồn](README.upstream.md) để biết đầy đủ ghi công và điều khoản.
- **Đóng góp CKAD trong lịch sử dự án** · [ckad-dojo](https://github.com/TiPunchLabs/ckad-dojo) của Xavier Guéret / TiPunch Labs · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).
