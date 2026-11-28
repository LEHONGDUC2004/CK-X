# Thiết kế: viết lại ckad-002 thành bài thi thử sát đề CKAD thật

Ngày: 2026-11-27 · Lab: `ckad-002` (`facilitator/assets/exams/ckad/002/`)

## 1. Mục đích

Sen đang luyện thi CKAD (đậu ở 66%). ckad-002 hiện tại cho điểm không phản ánh đúng khả năng khi thi thật vì:
- 18/20 câu tạo mới từ đầu: setup chỉ dọn namespace.
- Đề mơ hồ: NetworkPolicy không cho tên, "service using image nginx".
- Có yêu cầu làm pod không chạy được (Q14).
- Script chấm chỉ nhận một cách làm đúng (Q8 `preStop.sleep`).
- Phụ thuộc internet (Helm/bitnami).
- Thiếu nhiều mảng của chương trình thật.

Mục tiêu: một bài 120 phút mà điểm số dự báo được kết quả thi thật.

## 2. Mục tiêu, không làm, phản mục tiêu

**Mục tiêu**
- Phủ đủ 5 mảng của chương trình CKAD, đúng tỷ trọng: Design & Build 20%, Deployment 20%, Observability & Maintenance 15%, Environment/Configuration/Security 25%, Services & Networking 20%.
- Phong cách đề thật:
  - Mỗi câu ghi host phải `ssh` và trọng số %; tổng 100%.
  - Phần lớn câu cho sẵn tài nguyên để sửa, hoặc file ở `/opt/course/<n>/`.
  - Mọi tên (tài nguyên, container, file, port) đều được nêu rõ.
  - Đề viết bằng tiếng Anh, như đề thật.
- Chấm cả trạng thái chạy khi đề ngụ ý phải chạy: pod Ready, rollout xong, Service có endpoint.
- Chấm theo kết quả, nhận mọi cách làm hợp lệ (bài học Q8).

**Không làm**
- Không đổi engine CK-X, định dạng lab hay giao diện.
- Không thêm podman; dùng docker có sẵn trên jumphost.
- Không giữ lại câu hỏi cũ chỉ để so sánh với lần làm được 96 điểm. Các report cũ đã có bản câu hỏi riêng.

**Phản mục tiêu (dù chạy được vẫn coi là hỏng)**
- Check cho điểm khi chưa làm gì. Chỉ cho phép check "tài nguyên dựng sẵn vẫn còn", tổng tối đa 2%.
- Yêu cầu tự mâu thuẫn: làm đúng mà pod vẫn crash.
- Đề phải đoán tên, hoặc có hai cách hiểu.
- Trong giờ thi cần internet cho thứ ngoài image (repo Helm, URL).
- Check chỉ nhận một dạng YAML khi có nhiều dạng đúng.

## 3. Ràng buộc

- Cluster k3d v1.31.5+k3s1:
  - cluster1 có 1 worker, cluster2 và cluster3 chỉ có server.
  - Ingress controller là Traefik (IngressClass `traefik`).
  - StorageClass `local-path` (WaitForFirstConsumer).
  - Có metrics-server; NetworkPolicy được thực thi (kube-router).
- Ba server: `ckad9999` → cluster1, `ckad9988` → cluster2, `ckad9977` → cluster3.
  - Setup của mỗi câu chạy trên server của câu đó, với KUBECONFIG của cluster đó.
  - Script chấm chạy từ `/tmp/exam-assets/scripts/validation/` trên cùng server.
- Jumphost (Ubuntu 22.04): kubectl 1.37 (có `-k`), helm 3.22, docker 29, python3, jq, nc. Không có podman, yq.
- Image kéo qua `registry-cache` (pull-through Docker Hub). Không có registry để push: câu image dùng `docker save`.
- Assets được đóng vào image facilitator lúc build (entrypoint nén `scripts/`). Muốn có hiệu lực phải build lại facilitator.
- **Thứ tự bắt buộc khi triển khai:** Terminate bài `6fa77271` trước khi build lại facilitator.
  - Report lấy `questions.json`/`answers.md` từ facilitator đang chạy. Build trước thì report của bài cũ sẽ lưu nhầm đề mới.
  - Terminate xoá cluster đang dùng, nên phải hỏi Sen trước.

## 4. Cách làm (đã chọn)

| Cách | Đánh đổi | Kết quả |
|---|---|---|
| **Viết lại ckad-002 ngay trong định dạng lab hiện có**: assessment.json, setup/validation scripts, answers.md, config.json; giữ 3 server | Không đụng engine; test được end-to-end như đợt rà 35 lab | **Chọn** |
| Tạo lab mới (ckad-028), giữ nguyên ckad-002 | Giữ được bài cũ để so sánh | Sen chọn sửa thẳng ckad-002 |
| Dồn về một cluster | Đơn giản hơn | Đề thật mỗi câu một host; lỗi nhầm host từng làm Sen mất 12 điểm |
| Helm kéo chart từ bitnami | Ít việc setup | Đề thật không có internet; bitnami không ổn định |

Bộ chủ đề: **theo chương trình thật** (Sen chọn), thay vì giữ 20 chủ đề cũ.

## 5. Danh sách câu (19 câu, 100%)

Quy ước chung:
- Namespace của mỗi câu được setup tạo sẵn; đề không còn "Ensure the namespace exists".
- File đầu vào và đầu ra nằm ở `/opt/course/<n>/` trên server của câu.

| # | Host | Mảng | % | Trạng thái ban đầu (setup) | Thí sinh phải | Chấm |
|---|---|---|---|---|---|---|
| 1 | ckad9988 | Build | 6 | `/opt/course/1/image/` có Dockerfile + app | build tag `sun-cipher:v1`, `docker save` ra `/opt/course/1/sun-cipher.tar`, chạy container `sun-cipher` nền, ghi log vào `/opt/course/1/logs` | tar chứa đúng tag; container chạy đúng tên; file log có dòng app in ra |
| 2 | ckad9999 | Build | 5 | `/opt/course/2/job.yaml` là một Job | chuyển thành CronJob `report` (schedule, `concurrencyPolicy: Forbid`, history limits, `activeDeadlineSeconds`, `backoffLimit`), apply | từng field; schedule chuẩn |
| 3 | ckad9977 | Build | 5 | Deployment `logger` ghi log ra file trong container | thêm sidecar `log-shipper` (busybox `tail -f`) dùng chung emptyDir | sidecar thường hoặc native sidecar đều được; có volume chung; pod Ready; log sidecar có nội dung |
| 4 | ckad9999 | Build | 4 | Deployment `catalog` chưa có volume | tạo PVC `catalog-data` (local-path, 1Gi, RWO), mount `/data`, thêm initContainer `seed` ghi file vào `/data` | PVC Bound; mount đúng; init chạy xong; pod Ready |
| 5 | ckad9988 | Deploy | 6 | Deployment `api` có 3 revision, revision mới nhất dùng image hỏng | rollback về revision dùng `nginx:1.25-alpine`; đặt `maxSurge: 1`, `maxUnavailable: 0` | image đúng; rollout Available; strategy đúng |
| 6 | ckad9999 | Deploy | 5 | `web-v1` (4 replica) sau Service `web` | tạo `web-v2` cho khoảng 20% traffic (tổng 5 pod), không sửa Service | v2 có 1 replica khớp selector của `web`; endpoints = 5; v1 vẫn 4 |
| 7 | ckad9977 | Deploy | 5 | Repo Helm `course` (local, python http.server) đã add; có 3 release, 1 release kẹt `pending-install` | xoá release `internal-v1`, upgrade `shop` lên chart `0.2.0`, cài `blog` với `replicaCount=2`, xoá release đang kẹt | trạng thái release; version chart; replicas |
| 8 | ckad9988 | Deploy | 4 | `/opt/course/8/` có kustomize base + overlay `prod` | trong overlay: đổi image tag, thêm label `env: prod`, patch replicas=3; `kubectl apply -k` | object trong ns có đủ thay đổi; base không bị sửa |
| 9 | ckad9977 | Observ. | 5 | Deployment `checkout` có readiness probe sai port/path, pod không Ready | sửa readiness, thêm liveness theo thông số đề | probe đúng; pod Ready |
| 10 | ckad9999 | Observ. | 7 | ns có 5 pod, 1 pod CrashLoop vì sai key ConfigMap | ghi tên pod lỗi vào file; ghi dòng log lỗi vào file; ghi danh sách pod theo memory (`kubectl top`); sửa cho pod chạy | nội dung file; pod Ready |
| 11 | ckad9988 | Observ. | 3 | `/opt/course/11/` có manifest dùng API đã gỡ (`autoscaling/v2beta2`, `apps/v1beta1`) | sửa sang API hiện hành, apply | object tồn tại với apiVersion mới; HPA trỏ đúng Deployment |
| 12 | ckad9999 | Env | 7 | Deployment `billing`, file `/opt/course/12/app.properties` | tạo ConfigMap từ file, Secret `billing-db` từ literal; mount Secret tại `/etc/db`, đưa key `DB_PASS` vào env, mount ConfigMap tại `/etc/app` | volume và env (`valueFrom` hoặc `envFrom`); pod Ready |
| 13 | ckad9977 | Env | 5 | Deployment `vault-agent` (busybox sleep) | `runAsUser: 1000`, `runAsNonRoot`, `allowPrivilegeEscalation: false`, drop ALL, `readOnlyRootFilesystem` | field ở mức pod hoặc container đều được; pod Ready (image chạy được với các ràng buộc này) |
| 14 | ckad9988 | Env | 6 | Deployment `reporter` đang dùng SA default, log báo forbidden | tạo SA `reporter`, Role (get/list/watch pods), RoleBinding; gán SA cho Deployment; ghi kết quả `kubectl auth can-i` vào file | `auth can-i` thật; SA trên pod; log hết forbidden |
| 15 | ckad9977 | Env | 4 | ns có ResourceQuota + LimitRange; Deployment `batch` không tạo được pod | đặt requests/limits đúng mức đề cho, 2 replica chạy | 2 pod Ready; giá trị trong giới hạn |
| 16 | ckad9999 | Env | 3 | CRD `backups.stable.example.com` đã cài | tạo CR `nightly` theo spec; ghi shortName của CRD vào file | CR tồn tại đúng spec; file |
| 17 | ckad9988 | Net | 7 | ns có `default-deny`; pod `frontend`, `api`, `db` | tạo NetworkPolicy `api-policy`: ingress từ frontend:8080, egress tới db:5432 và DNS 53 | thử kết nối thật: frontend→api được, khác bị chặn, api→db được, api resolve DNS |
| 18 | ckad9977 | Net | 6 | Service `store` sai selector và targetPort | sửa để có endpoint và curl được; tạo NodePort `store-np` port 30080 | endpoints; curl qua ClusterIP; nodePort |
| 19 | ckad9999 | Net | 7 | Service `web`, `api` có sẵn | tạo Ingress `shop` (class traefik, host `shop.local`): `/api` → api:8080, `/` → web:80, pathType Prefix | spec; curl qua Traefik với Host header trả đúng backend |

Tổng: Build 20, Deploy 20, Observ. 15, Env 25, Net 20 = 100. Mỗi server 6–7 câu, xen kẽ để phải đổi host.

## 6. Quy ước viết đề và chấm

- **Mở đầu mỗi câu** theo mẫu: `Use: ssh ckad9988` (không ghi `Task weight`, đề thật đã bỏ). Tiếp theo là các bước đánh số, có tên đầy đủ.
- **Check:** tổng weightage của một câu bằng % của câu đó; `totalMarks: 100`.
  - Check ưu tiên kết quả (`kubectl` đọc spec đã chuẩn hoá, endpoints, `auth can-i`, curl hoặc `nc` từ pod tạm), không grep chuỗi YAML.
  - Pod tạm dùng cho check được dọn sau khi chạy.
- **Setup:** chạy lại được nhiều lần (idempotent). Dùng image nhỏ có trong cache (`nginx:1.25-alpine`, `busybox:1.36`, `postgres:16-alpine` có `POSTGRES_PASSWORD`). Ghi file `/opt/course/<n>` trên đúng server.
- **answers.md:** lời giải từng câu bằng lệnh ngắn nhất kiểu thi thật, cộng một dòng "bẫy thường gặp".
- **labs.json:**
  - Tên mới: `02 · CKAD Real-Exam Simulation · [Hard] · ✦ Claude gen`.
  - Mô tả theo 5 mảng; `examDurationInMinutes: 120`.
  - `config.json` giữ 3 server, `totalMarks: 100`, ngưỡng 66/80/90.

## 7. Kiểm thử (điều kiện xong)

Chạy như bài thi thật trên stack local:
1. Terminate bài cũ (sau khi Sen đồng ý).
2. Build lại facilitator.
3. Tạo exam ckad-002 và chờ READY.
4. **Chấm khi chưa làm gì: tối đa 2/100.**
5. Áp toàn bộ lời giải trong answers.md bằng script test (để ở scratchpad, không commit).
6. **Chấm lại: 100/100.**
7. Thêm một lần chấm với các lỗi điển hình, mỗi lỗi phải mất đúng phần điểm của nó:
   - sai label/selector;
   - thiếu DNS egress;
   - sai namespace;
   - `preStop`/sidecar dạng khác vẫn phải được nhận.

Sau cùng commit trên nhánh riêng và báo kết quả cho Sen.

## 8. Để người làm tự quyết

- Nội dung app trong câu 1, 3, 10 (script shell nhỏ in log).
- Chart Helm của câu 7 (`helm create` rồi chỉnh); cách giữ http.server sống trong suốt giờ thi (nohup và ghi pid).
- Tên namespace của từng câu: ngắn và khác nhau.
- Giá trị cụ thể của quota, probe, schedule, miễn là đề nêu rõ.

## 9. Quyết định của Claude sau khi rà thiết kế (Sen kiểm tra)

Đây là những chỗ mình tự quyết sau khi đọc lại thiết kế với vai trò người sẽ viết đề:
- **Câu 19:** jumphost không tới được IP của node k3d. Vì vậy check gọi Ingress từ một pod tạm trong cluster, tới `traefik.kube-system` kèm Host header.
- **Câu 17:** pod `api` nghe cổng 8080 (nginx cấu hình cổng 8080), `db` là `postgres:16-alpine` có `POSTGRES_PASSWORD`. Như vậy check kết nối thật chạy được.
- **Câu 14:** app gọi API bằng `curlimages/curl` với token của ServiceAccount. Không dùng image bitnami.
- **Câu 10:** số liệu memory thay đổi liên tục, nên check file `kubectl top` chỉ đòi header và đủ tên các pod trong namespace, không đòi đúng thứ tự.
- **Câu 5:** revision 1 dùng `nginx:1.25-alpine`, revision 2 dùng `1.26-alpine`, revision 3 dùng image hỏng. Gõ `rollout undo` không kèm `--to-revision=1` sẽ ra sai.
- **Ngưỡng điểm:** ý nghĩa của `lowScore`/`mediumScore`/`highScore` sẽ kiểm trên trang kết quả trước khi đặt giá trị, sao cho 66 là mốc đậu.
- **Chuẩn chung:** thiết kế này tuân theo checklist trong `2026-11-27-real-exam-checklist-design.md`.
