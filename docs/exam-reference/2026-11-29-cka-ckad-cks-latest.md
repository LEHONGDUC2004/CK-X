# CKA / CKAD / CKS — thông tin mới nhất và đối chiếu với lab CK-X

Thu thập ngày **29/11/2026**, kiểm tra lại và cập nhật ngày **24/12/2026**. Mục đích: rà soát các lab CK-X (cka-001…006, ckad-001…006, cks-001/002) xem có khớp với kỳ thi thật hay không.

Mức tin cậy của nguồn:

- **[CT]**: trang chính thức của Linux Foundation (LF) hoặc CNCF.
- **[CĐ]**: cộng đồng (blog, forum, người đã thi). Một nguồn cộng đồng đơn lẻ thì chỉ nên tham khảo.

---

## 1. Tóm tắt nhanh

1. **Kubernetes v1.37 cho cả ba kỳ thi** [CT]. Trang khoá thi, trang hướng dẫn và FAQ đều ghi "currently running Kubernetes v1.37". LF cam kết nâng lên bản minor mới khoảng 4–8 tuần sau khi Kubernetes phát hành.
   → Mọi lab CKAD, CKA, CKS của CK-X đều chạy **v1.37.0** (xem mục 8).
   → Ngày 23/12/2026: trang chính thức vẫn ghi v1.37, nhưng Kubernetes **v1.38.0 đã phát hành**. Đề thật sẽ lên v1.38 trong khoảng 4–8 tuần. Khi đó cần nâng lab theo (kindest/node, `KUBECTL_VERSION` trong `jumphost/Dockerfile`).
2. **Curriculum không đổi nội dung.** File `CKA_Curriculum_v1.37.pdf` giống hệt từng byte với `v1.35`. CKAD v1.37 cũng giống hệt v1.35, CKS v1.37 giống hệt v1.34. Mình đã kiểm tra bằng SHA-256 trên file tải về; chỉ có tên file đổi số phiên bản.
3. **Không hiện trọng số từng câu** [CĐ]. LF bỏ trọng số từ khoảng tháng 1/2024, được hai thread KodeKloud xác nhận (2024 và 10/2026). Trang chính thức không nói có hay không. Lab CK-X đã bỏ dòng `Task weight` (commit `231bb06`).
4. **Mỗi câu làm trên một host riêng** [CT]. Đầu mỗi câu có một ô ghi `ssh <nodename>`. Làm xong thì `exit` về máy `base`. Không ssh lồng nhau. Máy `base` không có công cụ.
5. **Đánh dấu (flag) câu để quay lại sau** [CĐ]: hai người thi CKA năm 2026 và một người thi CKAD đều xác nhận.
6. **CKS có danh sách tài liệu được mở riêng** [CT]: Falco, bom, etcd, ingress-nginx, Cilium, Istio. **Không có** Trivy, AppArmor hay Helm (xem mục 5).
7. **Quy tắc CARE mới** [CT]: đạt hoặc gia hạn CKS **từ 18/06/2026** thì CKA tự gia hạn theo ngày hết hạn của CKS.
8. **etcd backup/restore không còn trong curriculum CKA** [CT + CĐ]. Curriculum CKA từ 2025 không còn dòng này, và một người thi CKA tháng 6/2026 cũng nói vậy. etcd giờ chỉ xuất hiện ở CKS (danh sách tài liệu có etcd.io) hoặc gián tiếp khi troubleshoot control plane.

---

## 2. Thông số chung [CT]

| Mục | CKA | CKAD | CKS |
|---|---|---|---|
| Phiên bản K8s | v1.37 | v1.37 | v1.37 |
| Thời gian | 2 giờ | 2 giờ | 2 giờ |
| Số câu | 15–20 câu thực hành | 15–20 | 15–20 |
| Điểm đạt | 66% | 66% | 67% |
| Điều kiện | không | không | phải đã đạt CKA |
| Giá niêm yết | $445 | $445 | $445 |
| Gói kèm | +THRIVE-ONE $625; +khoá LFS258 $645 | +THRIVE-ONE $625; +LFD259 $645 | +THRIVE-ONE $625; +LFS260 $645 |
| Thi lại | 1 lần miễn phí | 1 lần | 1 lần |
| Hạn đăng ký thi | 12 tháng kể từ khi mua | 12 tháng | 12 tháng |
| Hiệu lực chứng chỉ | 2 năm | 2 năm | 2 năm |
| killer.sh | 2 lượt, mỗi lượt 36 giờ, có chấm điểm | như CKA | như CKA |
| Ngôn ngữ đề | Anh, Trung giản thể, Nhật | như CKA | như CKA |
| Kết quả | email trong 24 giờ, chấm tự động | như CKA | như CKA |

Ghi chú:

- Gói "-SINGLE" (CKA-SINGLE, CKAD-SINGLE, CKS-SINGLE) **không** kèm killer.sh.
- CKA và CKAD đạt trước 01/04/2024 có hiệu lực 3 năm.
- Gia hạn bằng cách thi đạt lại trước khi hết hạn.
- Tháng 11/2026 đang có khuyến mãi Black Friday (giảm tới 65%). Giá ở bảng trên là giá niêm yết.
- Thi qua **PSI Bridge** bằng **PSI Secure Browser** (dựa trên Chrome):
  - Chỉ một màn hình; khuyên dùng màn hình 15" trở lên, độ phân giải 1080p.
  - Không được thi trong máy ảo.
  - Phải mở kết nối HTTPS tới `*.s3.amazonaws.com`.
  - Phải bắt đầu trong vòng 30 phút sau giờ hẹn, nếu không bị tính vắng mặt.
  - Mất kết nối thì đồng hồ vẫn chạy, không được cộng thêm giờ.

---

## 3. Curriculum (domain, trọng số, năng lực) [CT]

Nguồn: file PDF trong repo `cncf/curriculum` (nhánh `main`), đọc bằng markitdown, đối chiếu với trang khoá thi trên training.linuxfoundation.org.

### CKA (`CKA_Curriculum_v1.37.pdf`)

| Domain | % | Năng lực |
|---|---|---|
| Storage | 10 | StorageClass và cấp volume động; loại volume, access mode, reclaim policy; quản lý PV/PVC |
| Troubleshooting | 30 | cluster và node; thành phần cluster; theo dõi tài nguyên cluster/ứng dụng; quản lý và đọc output stream của container; Service và mạng |
| Workloads & Scheduling | 15 | Deployment, rolling update/rollback; ConfigMap/Secret; **workload autoscaling**; primitive tự phục hồi; admission và scheduling của Pod (limits, node affinity…) |
| Cluster Architecture, Installation & Configuration | 25 | RBAC; chuẩn bị hạ tầng; tạo/quản lý cluster bằng kubeadm; vòng đời cluster (nâng cấp); control plane HA; **Helm và Kustomize để cài thành phần cluster**; **extension interfaces (CNI, CSI, CRI…)**; **CRD, cài và cấu hình operator** |
| Services & Networking | 20 | kết nối giữa Pod; NetworkPolicy; ClusterIP/NodePort/LoadBalancer và endpoints; **Gateway API để quản lý Ingress traffic**; Ingress controller và Ingress resource; CoreDNS |

PDF ghi nhầm tên domain là "Servicing and Networking". Trang khoá thi ghi "Services & Networking".

### CKAD (`CKAD_Curriculum_v1.37.pdf`)

| Domain | % | Năng lực |
|---|---|---|
| Application Design and Build | 20 | định nghĩa, build, sửa container image; chọn đúng workload (Deployment, DaemonSet, CronJob…); mẫu Pod nhiều container (sidecar, init…); volume bền và tạm |
| Application Deployment | 20 | chiến lược triển khai (blue/green, canary) bằng primitive K8s; Deployment và rolling update; **Helm để triển khai package có sẵn**; **Kustomize** |
| Application Observability and Maintenance | 15 | **API deprecations**; probe và health check; công cụ CLI có sẵn để theo dõi; log container; debug |
| Application Environment, Configuration and Security | 25 | **CRD, Operator**; authentication, authorization, admission control; requests, limits, quota; resource requirements; ConfigMap; Secret; ServiceAccount; SecurityContext, Capabilities |
| Services and Networking | 20 | NetworkPolicy cơ bản; truy cập ứng dụng qua Service (tạo và troubleshoot); Ingress rule |

CKAD **không** có Gateway API trong curriculum, và danh sách tài liệu được mở của CKAD cũng không có trang Gateway API.

### CKS (`CKS_Curriculum v1.37.pdf`)

| Domain | % | Năng lực |
|---|---|---|
| Cluster Setup | 15 | NetworkPolicy để giới hạn truy cập; CIS benchmark (etcd, kubelet, kubedns, kube-apiserver); Ingress có TLS; bảo vệ metadata và endpoint của node; kiểm tra binary trước khi triển khai |
| Cluster Hardening | 15 | RBAC tối thiểu; cẩn thận với ServiceAccount (tắt mặc định, quyền tối thiểu); giới hạn truy cập API; nâng cấp K8s để tránh lỗ hổng |
| System Hardening | 10 | giảm bề mặt OS; IAM quyền tối thiểu; giảm truy cập mạng ra ngoài; AppArmor, seccomp |
| Minimize Microservice Vulnerabilities | 20 | Pod Security Standards; quản lý Secret; cô lập (multi-tenancy, sandboxed container); mã hoá Pod-to-Pod (**Cilium, Istio**) |
| Supply Chain Security | 20 | giảm footprint image; hiểu chuỗi cung ứng (**SBOM**, CI/CD, artifact repository); bảo vệ chuỗi cung ứng (registry được phép, ký và xác thực artifact); phân tích tĩnh (**Kubesec, KubeLinter**) |
| Monitoring, Logging and Runtime Security | 20 | phân tích hành vi để phát hiện tấn công; phát hiện mối đe doạ ở mọi lớp; điều tra các giai đoạn tấn công; container bất biến khi chạy; **audit log** |

Mâu thuẫn: file `cks/README.md` trong repo CNCF ghi Cluster Setup 10% và System Hardening 15%, ngược với PDF và trang khoá thi (15% / 10%). Nên tin PDF và trang khoá thi.

---

## 4. Môi trường thi [CT, trừ chỗ ghi CĐ]

Lấy từ trang "Important Instructions" của CKA/CKAD và của CKS (hai trang ghi giống nhau ở phần này).

- **Remote desktop Linux**, có Firefox bên trong. Nút +/- trên thanh công cụ PSI dùng để phóng to chữ. Content Panel bên trái chứa đề, kéo được độ rộng.
- **Mỗi câu một host**: ô thông tin đầu câu ghi `ssh <nodename>`. Làm xong `exit` về `base`.
  - Không hỗ trợ ssh lồng nhau.
  - **Không reboot máy `base`**: reboot không khởi động lại môi trường thi.
- **Quyền root**: `sudo -i` trên mọi host, hoặc `sudo` cho từng lệnh.
- **Có sẵn trên các host ssh**: `kubectl` kèm alias `k` và bash completion, `yq`, `curl`, `wget`, `man`.
  - Máy `base` **không** có các công cụ này.
  - Trang chính thức không nhắc tới `jq`, `tmux`, `helm`, `trivy`, `falco`. Các câu cần công cụ nào thì sẽ có sẵn hoặc có hướng dẫn trong ô Quick Reference.
- **Phím tắt**:
  - Terminal: copy `Ctrl+Shift+C`, paste `Ctrl+Shift+V` (hoặc chuột phải). Ứng dụng khác trong remote desktop: `Ctrl+C`/`Ctrl+V`.
  - Dùng `Ctrl+Alt+W` thay `Ctrl+W`, vì `Ctrl+W` đóng tab Chrome.
  - Tìm con trỏ: `Ctrl+Alt+K`.
  - **Cấm phím INSERT**: trong vim gõ `i` để vào chế độ chèn.
  - Có bàn phím ảo trên desktop cho ký tự đặc biệt.
- **Quick Reference box** ở mỗi câu, có link tài liệu riêng cho câu đó.
- **[CĐ] Theo người đã thi**:
  - Flag được câu.
  - Alias tự đặt mất sau mỗi lần ssh (nhưng `k` có sẵn).
  - Trình duyệt không tự mở trang docs.
  - Môi trường lag hơn máy cá nhân.
  - CKA có khoảng 16 câu (một người thi tháng 6/2026).
  - killer.sh dùng cùng kiểu remote desktop, mỗi lượt 17 câu.

---

## 5. Tài liệu được mở trong lúc thi [CT]

| Tài liệu | CKA | CKAD | CKS |
|---|:-:|:-:|:-:|
| https://kubernetes.io/docs/ (được dùng ô search của trang, không mở kết quả tìm kiếm bên ngoài) | ✓ | ✓ | ✓ |
| https://kubernetes.io/blog/ | ✓ | ✓ | ✓ |
| https://helm.sh/docs/ | ✓ | ✓ | – |
| https://gateway-api.sigs.k8s.io/ | ✓ (chỉ CKA) | – | – |
| https://falco.org/docs/ | – | – | ✓ |
| https://kubernetes-sigs.github.io/bom/cli-reference/ | – | – | ✓ |
| https://etcd.io/docs/ | – | – | ✓ |
| https://kubernetes.github.io/ingress-nginx/user-guide/nginx-configuration/ | – | – | ✓ |
| https://docs.cilium.io/ | – | – | ✓ |
| https://istio.io/latest/docs/ | – | – | ✓ |
| Tài liệu trong ô Quick Reference của từng câu | ✓ | ✓ | ✓ |
| Hướng dẫn hiện trong terminal, tài liệu trong `/usr/share`, package của distro | ✓ | ✓ | ✓ |

Bản dịch của kubernetes.io (ví dụ `/zh/docs/`) cũng được phép, nhưng LF khuyên dùng bản tiếng Anh.

Trivy và AppArmor **không** có trong danh sách CKS. Nếu một câu cần chúng, tài liệu sẽ nằm trong Quick Reference của câu đó.

---

## 6. Báo cáo thi thực tế [CĐ]

| Nguồn | Kỳ thi | Thời điểm | Ghi nhận |
|---|---|---|---|
| dev.to, Atsushi Suzuki | CKA | thi 11/01/2026, đạt 72%, K8s **v1.34** | ssh mỗi câu; flag câu; tập copy/paste trên Mac; Helm kèm CRD; Kustomize; **chuyển Ingress sang Gateway + HTTPRoute**; NetworkPolicy; CRD; CNI/CSI/CRI; troubleshooting. Tác giả cho rằng phần mới chiếm khoảng một nửa đề |
| dcassisi.com | CKA | bài 09/06/2026, 95%, khoảng 16 câu | Deployment; **PriorityClass**; StorageClass/PV; Ingress; ConfigMap; resource limits; Helm; CRD; troubleshooting cluster; **HPA**; **Gateway API**; không còn etcd maintenance; còn dư 40 phút |
| dcassisi.com | CKAD | thi 10/2024 (đăng bài 01/2026) | ssh, exit, sang câu sau; flag; Kustomize có trong đề; killer.sh khó hơn đề thật |
| KodeKloud forum | CKA | 25/10/2026 | không còn trọng số; không ghi tên domain; mỗi câu có ô tài liệu tham khảo; có flag |
| Nhiều bài hướng dẫn 2026 | CKS | – | các công cụ hay được nhắc: kube-bench, Trivy, Falco, AppArmor/seccomp, Cilium (mã hoá WireGuard/IPsec), bom (SBOM SPDX), audit policy. Đây là tài liệu ôn, **không phải** báo cáo thi tận tay |

Chưa tìm được báo cáo tận tay nào của CKS năm 2026 mà đọc được.

---

## 7. Các điểm còn mâu thuẫn hoặc chưa rõ

- **Phiên bản trong đề**: báo cáo tháng 1/2026 ghi v1.34, trong khi trang chính thức hiện ghi v1.37. Điều này khớp với chu kỳ nâng phiên bản 4–8 tuần.
  - Tháng 10/2026 có một blog nói CKA/CKS còn ở v1.35. Trang chính thức (cập nhật 25/11/2026) đã ghi v1.37 cho cả ba, nên coi blog đó là cũ.
  - Link "Curriculum Overview" trên trang CKA vẫn trỏ tới file v1.35, trang CKS trỏ tới v1.34. Nội dung các file này giống hệt bản v1.37.
- **Trọng số câu**: không có trang chính thức nào nói rõ. Chỉ có nguồn cộng đồng (xem mục 1).
- **Các công cụ `jq`, `tmux`, `helm`** có sẵn trên host thi hay không: trang chính thức không liệt kê.
- **Số cluster và CNI** trong đề thật: không có nguồn chính thức.
- **Bài KodeKloud về CKS (06/2026)** nói "mỗi task có posted weight". Điều này mâu thuẫn với thread forum KodeKloud tháng 10/2026, và có vẻ bài viết chép thông tin cũ.

---

## 8. Đối chiếu với lab CK-X (trạng thái ngày 24/12/2026)

Kiểm chứng ngày 24/12/2026: mỗi lab được thi thử trọn đề qua app trên cluster mới, làm theo thứ tự câu. Đáp án mẫu đạt trọn điểm ở cả 16 lab. Bộ kiểm tra dùng lại được: `CK-X-backups/2026-12-23_audit/`.

### 8.1 Môi trường

| Mục | Đề thật | CK-X hiện tại | Đánh giá |
|---|---|---|---|
| Phiên bản K8s | v1.37 | v1.37.0 cho mọi lab CKAD, CKA, CKS (kind, kubeadm thật). Câu nâng cấp node (cka-001 Q10, cks-002 Q20) hạ worker xuống 1.36.7 lúc dựng đề | ✓ |
| Kiểu cluster | kubeadm | **CKA và CKAD đều chạy kind (kubeadm thật).** CKAD dùng profile `ckad`: kindnet, **ingress-nginx v1.15.1** (IngressClass `nginx`, Service NodePort), **metrics-server v0.9.1**, StorageClass `standard`. Không có Traefik, LoadBalancer không có IP (giống đề thật) | ✓ |
| Thời gian | 120 phút | 120 phút cho mọi lab | ✓ |
| Số câu | 15–20 | CKA 16/16/16/18/20/20; CKAD 19/19/19/19/20/20; CKS 17/20 | ✓ |
| Trọng số câu | không hiện | không hiện | ✓ |
| Thông tin quanh câu hỏi | ô `ssh <nodename>` và ô Quick Reference (link tài liệu của câu); không ghi tên domain [CĐ] | chỉ có dòng ssh; đã bỏ dòng *Concepts* và *Namespace* (trước đây lộ chủ đề của lời giải, ví dụ `subpath`, `native-sidecar`) | ⚠ chưa có ô Quick Reference, khó hơn đề thật một chút |
| Điểm đạt | CKA/CKAD 66%, CKS 67% | trang kết quả ghi Passed / Not passed theo đúng mốc này (`lowScore` trong `config.json`) | ✓ |
| ssh theo câu | `ssh <nodename>` ở đầu câu | ``Use: `ssh ckad9999` `` (ckad9988, ckad9977), một số câu ssh thẳng vào node (`cluster2-control-plane`…) | ✓ về cách làm. Tên host khác đề thật, không sao |
| ssh lồng nhau | **không hỗ trợ**, ssh thẳng vào host của câu | một số câu CKA/CKS ghi `ssh ckad9977` rồi mới `ssh cluster3-control-plane` | ⚠ khác đề thật. Đề thật ssh thẳng tới node |
| Máy base | không có công cụ | jumphost có đủ công cụ | ⚠ dễ hơn đề thật một chút |
| alias `k` và completion | có | có | ✓ |
| `yq` | có | có trên jumphost (v4) | ✓ |
| `jq`, `helm`, `vim`, `curl`, `wget`, `man` | jq/helm không được nhắc; còn lại có | đều có | ✓ |
| `kustomize` riêng | không nhắc (dùng `kubectl kustomize`/`-k`) | không có binary riêng, có `kubectl kustomize` (v5.8.1) | ✓ |
| `trivy`, `bom` | CKS: theo câu | có trên jumphost | ✓ cho CKS |
| `falco`, `kube-bench`, `crictl`, `etcdctl` | CKS/CKA: theo câu, thường cài trên node | có trên node ở câu cần dùng (`crictl` mọi node, `etcdctl` trên control plane) | ✓ |
| CNI | không công bố | kindnet, có thực thi NetworkPolicy (ví dụ cka-004 Q6 chấm bằng traffic thật). Một số câu CKA yêu cầu tự cài CNI | ✓ |
| Tài liệu được mở | danh sách ở mục 5 | trình duyệt trong remote desktop mở tự do | ℹ tự giới hạn khi luyện |

### 8.2 Độ phủ chủ đề mới

Số trong các bảng là **số câu** có chủ đề đó. Chỉ dùng để nhận ra chỗ thiếu.

**CKA** (lab 001…006, số **câu** có chủ đề, đếm lại ngày 23/12/2026):

| Chủ đề (curriculum) | 001 | 002 | 003 | 004 | 005 | 006 | Nhận xét |
|---|---|---|---|---|---|---|---|
| kubeadm: nâng cấp node | 1 | 0 | 0 | 0 | 0 | 0 | cka-001 Q10 (thêm 23/12/2026) |
| kubeadm: chứng chỉ, token, join | 1 | 1 | 0 | 0 | 0 | 1 | ok |
| Helm | 1 | 0 | 0 | 1 | 1 | 0 | ok; cka-005 Q15 (sửa release hỏng) thêm 23/12/2026 |
| Kustomize | 0 | 0 | 1 | 0 | 0 | 1 | ok; cka-006 Q15 (cài operator) thêm 23/12/2026 |
| CRD / operator | 1 | 0 | 0 | 2 | 0 | 2 | ok |
| Autoscaling (HPA) | 0 | 0 | 1 | 1 | 0 | 0 | ok |
| Gateway API | 1 | 0 | 0 | 1 | 1 | 1 | ok, chấm theo spec vì không có controller |
| CoreDNS / DNS | 1 | 1 | 1 | 0 | 1 | 1 | ok |
| NetworkPolicy | 1 | 1 | 0 | 1 | 2 | 1 | ok |
| StorageClass / PV / PVC | 2 | 2 | 2 | 2 | 2 | 1 | ok |
| PriorityClass | 0 | 0 | 1 | 1 | 1 | 2 | ok |
| CNI | 0 | 0 | 0 | 1 | 0 | 0 | cka-004 Q16 |
| Chuẩn bị node (gói, service, sysctl) | 0 | 0 | 0 | 1 | 0 | 0 | cka-004 Q17, giống câu cri-dockerd của đề thật |
| etcd | 0 | 0 | 0 | 1 | 0 | 0 | chỉ còn cka-004 Q15. Ba câu etcd khác đã thay vì curriculum không còn backup/restore |
| HA control plane | 0 | 0 | 0 | 0 | 0 | 0 | ℹ chưa có câu nào: khó dựng trên kind |

cka-004 đã được chia lại điểm theo tỷ trọng chính thức. Trước đó Troubleshooting chỉ chiếm 19% thay vì 30%.

**CKAD** (lab 001…006, đếm lại ngày 01/12/2026 theo `concepts` trong `assessment.json`):

| Chủ đề | 001 | 002 | 003 | 004 | 005 | 006 | Nhận xét |
|---|---|---|---|---|---|---|---|
| Build image (Dockerfile) | 1 | 1 | 1 | 0 | 1 | 0 | ok |
| Job / CronJob | 1 | 1 | 0 | 1 | 1 | 4 | ok |
| StatefulSet / DaemonSet | 1 | 0 | 1 | 0 | 2 | 1 | ok |
| Sidecar / init / adapter | 1 | 2 | 1 | 1 | 1 | 1 | ok |
| PV / PVC | 0 | 1 | 1 | 1 | 1 | 1 | ok |
| Canary / blue-green | 1 | 1 | 0 | 1 | 1 | 0 | ok |
| Helm | 1 | 1 | 2 | 1 | 1 | 1 | ok |
| Helm: sửa chart lỗi | 0 | 0 | 0 | 0 | 1 | 0 | ckad-005 Q6 (thêm 01/12/2026) |
| Kustomize | 1 | 1 | 0 | 1 | 0 | 2 | ok |
| API deprecation | 0 | 1 | 1 | 0 | 0 | 1 | ok (3/6 lab) |
| Probe | 1 | 1 | 1 | 1 | 2 | 2 | ok |
| kubectl top / logs | 1 | 1 | 1 | 0 | 1 | 1 | ok |
| Debug (events, ephemeral container) | 1 | 1 | 1 | 4 | 1 | 1 | ok |
| CRD | 1 | 1 | 0 | 1 | 0 | 1 | Operator chỉ có qua CRD |
| RBAC / ServiceAccount | 0 | 1 | 1 | 1 | 1 | 2 | ok |
| SecurityContext / capabilities | 1 | 1 | 1 | 0 | 2 | 1 | ok |
| Quota / LimitRange | 1 | 1 | 0 | 1 | 1 | 1 | ok |
| QoS class | 1 | 0 | 0 | 0 | 0 | 0 | ckad-001 Q14 (thêm 01/12/2026) |
| Pod Security Admission (nhãn namespace) | 0 | 1 | 0 | 0 | 0 | 0 | ckad-002 Q13 (thêm 01/12/2026), bẫy `seccompProfile` |
| HPA | 0 | 1 | 0 | 0 | 0 | 2 | ok |
| NetworkPolicy | 1 | 1 | 1 | 1 | 2 | 1 | ok |
| Service (tạo, sửa, Endpoints tạo tay, ExternalName) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ok |
| Ingress | 1 | 2 | 2 | 2 | 1 | 1 | ok |
| Gateway API | 0 | 0 | 0 | 0 | 0 | 0 | không có trong curriculum CKAD |

**CKS** (cks-001 và cks-002 viết lại ngày 23/12/2026, đúng tỷ trọng 15/15/10/20/20/20):

| Chủ đề | 001 | 002 | Nhận xét |
|---|---|---|---|
| NetworkPolicy, Ingress TLS, kube-bench | 3 | 3 | ok |
| RBAC, ServiceAccount, chứng chỉ người dùng, cờ apiserver, nâng cấp | 3 | 4 | ok |
| seccomp, dịch vụ thừa, sudoers | 2 | 2 | ok |
| PSS, Secret, gVisor, mã hoá at rest | 3 | 4 | ok |
| SBOM, Trivy, kubesec, registry được phép, ImagePolicyWebhook | 3 | 4 | ok |
| Falco, audit log, container bất biến, tìm tiến trình lạ | 3 | 3 | ok |

Curriculum có nhưng hai lab CKS **chưa có**: mã hoá Pod-to-Pod (Cilium, Istio), kiểm tra binary (sha512), KubeLinter, AppArmor. Bảng câu của cks-003…006 trong `docs/superpowers/specs/2026-12-01-cks-family-design.md` phủ các mục này, trừ AppArmor (kernel của OrbStack không có).

### 8.3 Việc còn lại

1. Nâng lab lên Kubernetes v1.38 khi trang chính thức đổi sang v1.38.
2. Viết cks-003…006 theo thiết kế đã có.
3. CKA: thêm câu cài/kiểm tra HA control plane nếu tìm được cách dựng gọn trên kind.
4. ssh thẳng vào node: đề thật không ssh lồng nhau, còn CK-X vẫn đi qua `ckad…` trước.

---

## 9. Nguồn

Chính thức:

- LF – CKA: https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/ (dateModified 25/11/2026)
- LF – CKAD: https://training.linuxfoundation.org/certification/certified-kubernetes-application-developer-ckad/ (25/11/2026)
- LF – CKS: https://training.linuxfoundation.org/certification/certified-kubernetes-security-specialist/ (25/11/2026)
- Important Instructions CKA & CKAD: https://docs.linuxfoundation.org/tc-docs/certification/tips-cka-and-ckad
- Important Instructions CKS: https://docs.linuxfoundation.org/tc-docs/certification/important-instructions-cks
- FAQ CKA/CKAD/CKS: https://docs.linuxfoundation.org/tc-docs/certification/faq-cka-ckad-cks
- Tài liệu được mở: https://docs.linuxfoundation.org/tc-docs/certification/certification-resources-allowed
- Candidate Handbook, phần làm bài: https://docs.linuxfoundation.org/tc-docs/certification/lf-handbook2/taking-the-exam
- Curriculum CNCF: https://github.com/cncf/curriculum (CKA/CKAD/CKS v1.37; bản cũ trong `old-versions/`)
- killer.sh FAQ: https://killer.sh/faq

Cộng đồng:

- KodeKloud, 10/2026: https://kodekloud.com/community/t/does-the-real-cka-exam-show-task-weights-domain-labels-and-let-you-flag-skip-questions/503089
- KodeKloud, 01/2024 (thread "CKAD exam - task weight didn't appear!", ảnh chụp do bạn gửi)
- Báo cáo thi CKA 2026 (dev.to): https://dev.to/suzuki0430/cka-certified-kubernetes-administrator-exam-report-2026-dont-rely-on-old-guides-mastering-the-534m
- Báo cáo thi CKA 06/2026: https://dcassisi.com/2026/06/09/i-passed-the-cka-my-exam-experience-2026/
- Báo cáo thi CKAD: https://dcassisi.com/2026/01/24/i-passed-the-ckad-my-exam-experience/
- KodeKloud blog về CKS 2026: https://kodekloud.com/blog/how-ai-reshapes-the-cks-exam-and-kubernetes-security-in-2026/

Không đọc được (403 hoặc lỗi):

- https://shweta-doe.medium.com/cka-exam-experience-2026-2694d7158aa2
- https://blog.prateekjain.dev/ckad-exam-experience-2026-how-i-passed-with-87-f1616a0865b1
- https://adamtheautomator.com/cks-certification-study-guide/
- https://medium.com/@alihanuludag/how-i-passed-the-cka-exam-in-2026-558b1a8702dd
