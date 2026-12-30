<div align="center">

# CKA Practice Vietnam 🇻🇳

**6 tuần học · 34 chuyên đề · 6 đề thi thử · 108 câu thực hành**

Dựng Kubernetes trên máy cá nhân, làm bài qua SSH và xem lại từng điểm đã mất.

[**Lộ trình**](#lo-trinh) · [**Cài đặt**](#cai-dat) · [**Làm bài**](#lam-bai) · [**Xem điểm**](#xem-diem) · [**Xử lý lỗi**](#xu-ly-loi) · [English](README.upstream.md)

</div>

> Bản tùy chỉnh của [minhhuan-sen/CK-X](https://github.com/minhhuan-sen/CK-X), dựa trên [CK-X Simulator của Sailor.sh](https://github.com/sailor-sh/CK-X). Dự án độc lập dành cho việc tự học. Các đề mô phỏng được tạo với sự hỗ trợ của AI, không phải đề chính thức của CNCF, Linux Foundation hay PSI.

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

> Các ví dụ lệnh dùng tên máy và tệp của KubeLab. Kho này tích hợp phần lý thuyết, không kèm môi trường KubeLab riêng. Khi thi, dùng đúng máy SSH và namespace trong đề. Không chạy lệnh dựng lại cụm trên máy thi.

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
## 1. Cài đặt

Chuẩn bị [Docker Desktop](https://www.docker.com/products/docker-desktop/) với Linux containers hoặc Docker Engine kèm Compose v2. Trên Windows, bật WSL 2. Mỗi đề CKA dựng **3 cụm Kubernetes**. Dự án gốc khuyến nghị 6–8 lõi CPU, RAM 16 GB và 40 GB ổ đĩa trống cho môi trường nhiều cụm. Cần Internet để tải image và chart.

> [!WARNING]
> Chỉ chạy trên máy thực hành đáng tin cậy. Một số container có đặc quyền và dịch vụ reset dùng Docker socket. Giữ cổng 30080 trên loopback. Không chuyển tiếp cổng ra Internet hoặc nhập thông tin đăng nhập thật vào lab.

**Lần đầu** — tải ZIP từ nút **Code → Download ZIP** rồi giải nén, hoặc clone repo bằng Git. Mở terminal trong thư mục có `docker-compose.yaml` và chạy lần lượt các lệnh sau.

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

Bản Việt Nam tích hợp [lộ trình học](app/public/cka-study.json), bổ sung tệp mở/dừng trên Windows, chọn CKA mặc định, dùng tên image cục bộ và tắt gửi thống kê của facilitator. Nội dung đề được giữ từ kho nguồn.

- **Nền tảng** · [Sailor.sh](https://github.com/sailor-sh/CK-X) · [Business Source License 1.1](LICENSE). Giữ nguyên giấy phép, thương hiệu và thông báo bản quyền. Giấy phép giới hạn việc cung cấp dịch vụ hosted/managed và sử dụng thương mại.
- **Bộ đề và bản tùy chỉnh nguồn** · [minhhuan-sen/CK-X](https://github.com/minhhuan-sen/CK-X). Xem [README nguồn](README.upstream.md) để biết đầy đủ ghi công và điều khoản.
- **Đóng góp CKAD trong lịch sử dự án** · [ckad-dojo](https://github.com/TiPunchLabs/ckad-dojo) của Xavier Guéret / TiPunch Labs · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).
