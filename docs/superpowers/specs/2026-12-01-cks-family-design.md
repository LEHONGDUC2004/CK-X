# Thiết kế họ CKS: cks-001 … cks-006

Ngày: 2026-12-01 · Theo `2026-11-27-six-labs-per-exam-design.md` và checklist C1–C11. Sen dặn làm luôn ("Sửa lại bộ đề cks theo format mới nhất… độ khó tương đương hoặc khó hơn thi thật"), không chờ duyệt bảng.

## Khuôn chung (format mới nhất, giống họ CKA)

- **Kubernetes v1.37.0**, ba cluster kind/kubeadm: `ckad9999`→cluster1, `ckad9988`→cluster2, `ckad9977`→cluster3, mỗi cluster 1 control plane + 1 worker. CNI kindnet (thực thi NetworkPolicy). Cluster nào có câu Ingress dùng profile `ckad` (ingress-nginx, IngressClass `nginx`, NodePort).
- Đầu câu: ``Use: `ssh <server>` `` hoặc ``Use: `ssh <server>`, then `ssh <node>` ``. **Không** có `Task weight`. `totalMarks` = 100, ngưỡng `lowScore 67 / mediumScore 80 / highScore 90` (điểm đạt CKS 67%).
- Tên trong `labs.json`: `NN · CKS Real-Exam Simulation N · [Hard] · ✦ Claude gen`; đề 5–6 `[Very Hard]`.
- Đề 1–4: 17–20 câu, đúng tỷ trọng curriculum: Cluster Setup 15, Cluster Hardening 15, System Hardening 10, Microservice Vulnerabilities 20, Supply Chain 20, Monitoring/Logging/Runtime 20.
- Đề 5–6: 20 câu = 15 × 4% + 5 câu sửa lỗi nhiều chỗ × 8% (40%). Mỗi lỗi chấm riêng, cộng một check hành vi. Không gợi ý lệnh.
- Câu làm hỏng/khởi động lại kube-apiserver là câu **cuối** trên cluster của nó.
- Công cụ: jumphost có `trivy`, `bom`, `kubesec`, `kube-linter`, `yq`, `istioctl`. Node được setup cài thêm khi cần: Falco (`falco-modern-bpf`), gVisor `runsc`, `kube-bench`, `etcdctl`. `crictl` có sẵn trên node kind.
- Mỗi câu có `answers.md` (lời giải 100% + một dòng "Common trap"). Mỗi câu thử 4 lần: chưa làm = 0, đáp án = 100%, lỗi điển hình mất đúng phần, cách làm khác vẫn đủ điểm.

## Hạ tầng không có (không ra câu, không giả lập)

| Chủ đề | Lý do |
|---|---|
| AppArmor | Kernel của OrbStack không bật AppArmor (`/sys/kernel/security/lsm` = capability,landlock,yama,bpflsm). Kubelet từ chối Pod có `appArmorProfile`. Luyện trên VM Linux thật (killer.sh) |
| Cilium (mã hoá WireGuard/IPsec) | Phải thay CNI của cả cluster. Mã hoá Pod-to-Pod được phủ bằng Istio mTLS |
| Module kernel, sysctl của node | Các node kind dùng chung kernel với máy host |
| `kubeadm upgrade apply` control plane | Node kind chỉ có image v1.37.0. Nâng cấp được phủ bằng worker 1.36 → 1.37 |

## cks-001 · ngang đề thật · 17 câu

| # | Host | Mảng | % | Trạng thái đầu → thí sinh làm | Chấm |
|---|---|---|---|---|---|
| 1 | ckad9999 | CS | 5 | Pod `role=api` ở `team-a` mở cho mọi nơi → default-deny ingress + chỉ cho Pod `role=frontend` từ namespace nhãn `team=frontend` vào TCP 8080 | traffic thật: được/bị chặn từ 3 nguồn |
| 2 | ckad9999 | CS | 5 | Cert/key cho `shop.secure.local` trong `/opt/course/2/` → Secret TLS `shop-tls`, Ingress `shop` (class nginx) TLS, HTTP chuyển sang HTTPS | curl qua ingress-nginx: cert đúng CN, 200; HTTP → 308 |
| 3 | ckad9999 | MS | 7 | Namespace `legacy-apps` có 5 Pod → ghi Pod vi phạm `baseline` vào file, gắn nhãn enforce baseline + warn restricted, xoá Pod vi phạm | file, nhãn, Pod vi phạm mất, Pod khác còn |
| 4 | ckad9999 | MS | 7 | Deployment `billing` đọc Secret qua env → mount file read-only `defaultMode 0400`, bỏ env, đổi mật khẩu | spec, Pod chạy, nội dung file |
| 5 | ckad9999 | SH | 5 | Profile seccomp cho sẵn `/opt/course/5/deny-chmod.json` → cài lên `cluster1-worker`, Pod dùng `Localhost` | profile trên node, `chmod` trong Pod bị EPERM |
| 6 | ckad9999 | SC | 7 | Tạo SBOM CycloneDX bằng trivy cho một image, quét SBOM, ghi CVE CRITICAL | file SBOM hợp lệ; danh sách CVE khớp trivy của checker |
| 7 | ckad9999 | SC | 6 | `/opt/course/7/deploy.yaml` có lỗi critical theo kubesec → sửa đến khi không còn critical, apply | checker chạy kubesec trên file; Deployment chạy |
| 8 | ckad9988 | CH | 5 | SA `ci-bot` có ClusterRoleBinding `cluster-admin` → Role chỉ get/list/watch/patch deployments trong `cicd` | `auth can-i` ma trận |
| 9 | ckad9988 | CH | 5 | Namespace `reports`: SA `reporter` tắt automount, xoá Secret token dài hạn, default SA tắt automount | spec, Pod không có token |
| 10 | ckad9988 | RT | 7 | Falco trên `cluster2-worker` → viết rule bắt package manager trong container (format output cho sẵn), tìm Deployment chạy apk, scale 0, lưu log | Falco nạp rule, Deployment 0, file đúng format |
| 11 | ckad9988 | RT | 7 | Audit log đã bật; một SA đã đọc Secret `prod-db` → tìm SA trong audit log, ghi ra file, xoá RoleBinding của nó | file, binding mất, binding khác còn |
| 12 | ckad9988 | MS | 6 | `runsc` có trên `cluster2-worker` → RuntimeClass `gvisor`, Pod chạy trong sandbox, ghi `uname -r` | Pod chạy gVisor, file |
| 13 | ckad9977 | CS | 5 | kube-bench FAIL: profiling của apiserver/controller-manager/scheduler, etcd `--client-cert-auth=false` → sửa | cờ, control plane khoẻ |
| 14 | ckad9977 | SH | 5 | Có thứ lắng nghe TCP 2323 trên `cluster3-worker` (systemd socket unit) → dừng, disable, xoá unit | không còn listener, unit mất |
| 15 | ckad9977 | SC | 7 | ValidatingAdmissionPolicy chỉ cho image từ `registry.k8s.io/` và `docker.io/library/` ở namespace nhãn `registry-policy=enforced` (cả initContainers) | server dry-run nhiều ca |
| 16 | ckad9977 | CH | 5 | Tạo user `auditor` qua CSR, kubeconfig ra file, chỉ list Pod ở `audit` | kubeconfig dùng được, quyền đúng |
| 17 | ckad9977 | RT | 6 | Namespace `immutable` có 5 Pod → xoá Pod không bất biến (privileged hoặc root FS ghi được) | Pod đúng bị xoá |

## cks-002 · ngang đề thật · 20 câu (rà mẫu cũ)

Giữ 18 câu cũ, đổi sang v1.37, format `Use:`, tổng 100%. Đề cũ thiếu System Hardening và yếu Runtime: câu 7 cũ (Secret cơ bản) thay bằng seccomp tự viết, thêm câu 17 (sudoers) và 19 (tìm tiến trình lắng nghe cổng). Câu nâng cấp worker thành 1.36.7 → 1.37.0.

| # | Host | Mảng | % | Nội dung |
|---|---|---|---|---|
| 1 | ckad9999 | CS | 5 | NetworkPolicy deny-all trừ DNS |
| 2 | ckad9999 | CS | 5 | Ingress TLS + ssl-redirect (chấm spec) |
| 3 | ckad9999 | CH | 4 | SA tắt automount, token qua projected volume |
| 4 | ckad9999 | MS | 5 | securityContext: UID 20000, root FS read-only, cấm leo quyền |
| 5 | ckad9999 | MS | 5 | Sửa Deployment cho chạy được dưới PSS restricted |
| 6 | ckad9999 | CH | 4 | Thu hẹp Role, Role mới + RoleBinding |
| 7 | ckad9999 | SH | 5 | **Mới:** tự viết profile seccomp chặn `unshare`/`mount` trên `cluster1-worker`, Deployment dùng nó |
| 8 | ckad9999 | MS | 5 | RuntimeClass gVisor cho mọi Deployment của namespace |
| 9 | ckad9999 | SC | 5 | bom SPDX cho image chứa libcrypto3 3.3.x |
| 10 | ckad9999 | SC | 5 | Trivy: xoá Pod có HIGH/CRITICAL |
| 11 | ckad9999 | SC | 5 | Sửa Dockerfile + manifest (static analysis) |
| 12 | ckad9988 | RT | 7 | Bật audit log + viết policy |
| 13 | ckad9988 | CH | 4 | apiserver: tắt anonymous, `Node,RBAC`, NodeRestriction |
| 14 | ckad9988 | MS | 5 | Mã hoá Secret at rest (aescbc) |
| 15 | ckad9988 | CS | 5 | kube-bench: kubelet + etcd |
| 16 | ckad9988 | RT | 7 | Falco: tìm Pod đọc `/etc/shadow` |
| 17 | ckad9988 | SH | 5 | **Mới:** user `deploy` trên `cluster2-worker` có `NOPASSWD: ALL` → chỉ được `systemctl restart kubelet`; khoá user `olduser` |
| 18 | ckad9977 | SC | 5 | ImagePolicyWebhook với backend thật |
| 19 | ckad9977 | RT | 6 | **Mới:** một container lắng nghe TCP 6666 trên `cluster3-worker` → tìm Pod bằng `ss`/`crictl`, ghi tên, scale Deployment về 0 |
| 20 | ckad9977 | CH | 3 | Nâng cấp `cluster3-worker` 1.36.7 → 1.37.0 (drain, uncordon) |

## cks-003 · ngang đề thật · 17 câu

| # | Host | Mảng | % | Trạng thái đầu → thí sinh làm | Chấm |
|---|---|---|---|---|---|
| 1 | ckad9999 | CS | 5 | Pod ở `public` gọi được kubelet API của node (10250) và 169.254.169.254 → NetworkPolicy egress cho mọi nơi trừ IP node và metadata | traffic thật: tới node bị chặn, tới Pod khác + DNS được |
| 2 | ckad9999 | CS | 5 | Ingress `portal` dùng cert sai CN và đã hết hạn → tạo cert mới bằng openssl (SAN, 365 ngày), thay Secret `portal-tls` | HTTPS trả cert mới có SAN đúng |
| 3 | ckad9999 | MS | 7 | istiod cài sẵn → bật injection cho `mesh`, restart Deployment, PeerAuthentication STRICT | có sidecar; traffic trong mesh được, từ ngoài mesh bị từ chối |
| 4 | ckad9999 | SH | 5 | kubelet `cluster1-worker` bật `seccompDefault` | cấu hình; Pod mới không khai báo vẫn `Seccomp: 2` |
| 5 | ckad9999 | SC | 7 | `/opt/course/5/manifests/` + `.kube-linter.yaml` → sửa mọi lỗi kube-linter, không đổi image | checker chạy kube-linter |
| 6 | ckad9999 | SC | 7 | Deployment `api`, `worker` ở `pinned` dùng tag → ghim digest của image đang chạy | image = repo@digest đang chạy, rollout xong |
| 7 | ckad9999 | RT | 7 | Falco trên `cluster1-worker` → đổi output rule "Terminal shell in container" sang format cho sẵn, lưu log, xoá Pod mở shell | Falco chạy với override; file; Pod đúng bị xoá |
| 8 | ckad9988 | CH | 5 | SA `helpdesk` có ClusterRole `edit` toàn cluster → chỉ get/list Pod và `pods/log` ở `shop` | `auth can-i` ma trận |
| 9 | ckad9988 | MS | 7 | Multi-tenancy: `tenant-a`, `tenant-b` chỉ nói chuyện trong namespace (+DNS), ResourceQuota, LimitRange | traffic thật; quota |
| 10 | ckad9988 | RT | 7 | Deployment nginx `static-site` phải bất biến: root FS read-only + emptyDir cho chỗ cần ghi | spec; Pod chạy; không ghi được vào `/usr/share/nginx/html` |
| 11 | ckad9988 | SC | 6 | 3 SBOM SPDX trong `/opt/course/11/` → tìm SBOM có CVE CRITICAL bằng trivy, xoá Deployment dùng image đó | Deployment đúng bị xoá |
| 12 | ckad9988 | CH | 5 | apiserver có `--kubernetes-service-node-port` → Service `kubernetes` lộ NodePort; đưa về ClusterIP | cờ mất, Service ClusterIP |
| 13 | ckad9977 | CS | 5 | kube-bench: etcd `--peer-client-cert-auth`/`--auto-tls`, controller-manager `--use-service-account-credentials`, scheduler `--bind-address` | cờ, control plane khoẻ |
| 14 | ckad9977 | CH | 5 | Gỡ mọi quyền của user `bob` và group `dev-team` (nhiều RoleBinding/ClusterRoleBinding) | `auth can-i --as` |
| 15 | ckad9977 | SH | 5 | `cluster3-worker` có user `backup` UID 0 và user `ci` trong nhóm sudo → xoá `backup`, bỏ `ci` khỏi sudo | `/etc/passwd`, `id ci` |
| 16 | ckad9977 | MS | 6 | EncryptionConfiguration aescbc `key1` → xoay khoá sang `key2`, mã hoá lại mọi Secret, bỏ `key1` | config; etcd có tiền tố `key2`; Secret đọc được |
| 17 | ckad9977 | RT | 6 | Một container chạy tiến trình ẩn `/tmp/.x/miner` → tìm bằng `crictl`/`ps` trên node, ghi namespace/Pod, xoá Pod | file, Pod mất |

Câu 16 làm apiserver khởi động lại, nên đứng cuối trên cluster3 về mặt setup: setup của câu 17 chạy trước bằng cách đặt Pod của câu 17 trước (setup chờ API).

## cks-004 · ngang đề thật · 18 câu

| # | Host | Mảng | % | Trạng thái đầu → thí sinh làm | Chấm |
|---|---|---|---|---|---|
| 1 | ckad9999 | CS | 4 | Chỉ ingress-nginx được vào Pod `web` ở `frontend` cổng 80 | traffic thật: qua Ingress được, Pod khác bị chặn |
| 2 | ckad9999 | CS | 4 | ingress-nginx chỉ nhận TLSv1.3 + HSTS 1 năm (ConfigMap controller), Ingress TLS cho `secure.app.local` | `openssl s_client -tls1_2` bị từ chối, header HSTS |
| 3 | ckad9999 | MS | 7 | Istio: `bank` đã STRICT → AuthorizationPolicy chỉ cho SA `teller` GET `/balance` của `ledger` | traffic thật theo SA và method |
| 4 | ckad9999 | SH | 5 | Deployment `net-tool` chạy privileged → bỏ privileged, drop ALL, chỉ thêm NET_ADMIN, NET_RAW; vẫn tạo được interface | spec; lệnh `ip link add` chạy |
| 5 | ckad9999 | SC | 7 | Dockerfile to (ubuntu, curl, root, secret trong layer) → viết lại nhỏ gọn, user không phải root, build và push vào registry của lab | image build được, user, không có secret/curl |
| 6 | ckad9999 | SC | 6 | Quét image ở `third-party` tìm một CVE cho trước, scale Deployment bị ảnh hưởng về 0 | đúng Deployment về 0 |
| 7 | ckad9999 | RT | 6 | Xoá Pod có thể thoát ra node (mount `/`, containerd socket, hostPID) ở `ops` | đúng Pod bị xoá |
| 8 | ckad9988 | CH | 5 | Token gắn với SA `metrics-reader` thời hạn 1h, audience cho trước, ra file; xoá token dài hạn | JWT `exp`/`aud`; Secret token mất |
| 9 | ckad9988 | SH | 5 | Static Pod `debug-proxy` trên `cluster2-control-plane` chạy `kubectl proxy` không xác thực ở cổng 8001 → gỡ | không còn listener 8001 |
| 10 | ckad9988 | RT | 7 | Rule Falco tự viết báo động giả quá nhiều → thêm exception cho image được phép, vẫn bắt Pod xấu; scale Pod xấu về 0 | Falco nạp rule; exception; đúng Deployment |
| 11 | ckad9988 | MS | 7 | PodSecurity mặc định toàn cluster bằng AdmissionConfiguration: enforce baseline, miễn `kube-system`, `monitoring` | file cấu hình, apiserver dùng, dry-run |
| 12 | ckad9988 | CH | 5 | AuthenticationConfiguration: anonymous chỉ được `/livez`, `/readyz`, `/healthz` | curl ẩn danh `/version` 401, `/readyz` 200 |
| 13 | ckad9977 | CS | 4 | Kiểm tra binary bằng sha512: xoá binary không khớp trong `/opt/course/13/bin` | binary đúng còn, sai mất |
| 14 | ckad9977 | CS | 3 | kube-bench kubelet `cluster3-worker`: 4.2.5 streaming timeout, 4.2.7 iptables chains, 4.2.11 rotate certs, 4.2.13 pod pids | config + kubelet chạy |
| 15 | ckad9977 | SC | 7 | ValidatingAdmissionPolicy cấm `:latest`/không tag, bắt `imagePullPolicy: Always` ở namespace nhãn `image-policy=strict` | server dry-run nhiều ca |
| 16 | ckad9977 | CH | 5 | kubelet `cluster3-worker` dùng `admin.conf` → về lại `kubelet.conf` của node | kubelet dùng identity `system:node:...` |
| 17 | ckad9977 | MS | 6 | Mật khẩu nằm trong ConfigMap → chuyển sang Secret, Deployment đọc từ Secret, xoá khoá khỏi ConfigMap | spec, Pod chạy |
| 18 | ckad9977 | RT | 7 | Audit policy đang ghi cả body của Secret → chỉ Metadata cho secrets, RequestResponse cho deployments ở `prod` | log không chứa dữ liệu Secret; có event đúng mức |

## cks-005 · khó hơn đề thật · 20 câu

| # | Host | Mảng | % | Nội dung |
|---|---|---|---|---|
| 1 | ckad9999 | CS | 4 | NetworkPolicy cho `db`: chỉ `app=api` ở `api` vào 5432 và `monitoring` vào 9187, egress chỉ DNS |
| 2 | ckad9999 | CS | 4 | Ingress xác thực client cert (mTLS) với CA cho sẵn |
| 3 | ckad9999 | MS | 4 | PSS restricted v1.37: Deployment có initContainer vi phạm |
| 4 | ckad9999 | MS | 4 | RuntimeClass gVisor có `scheduling.nodeSelector` |
| 5 | ckad9999 | SC | 4 | `trivy config` thư mục manifest: sửa mọi lỗi HIGH |
| 6 | ckad9999 | SC | 8 | ValidatingAdmissionPolicy cấm registry lạ không có tác dụng. Lỗi: binding trỏ sai tên policy; `validationActions: [Audit]`; CEL bỏ sót initContainers; chỉ khớp CREATE, không khớp UPDATE |
| 7 | ckad9999 | RT | 4 | Container ID trong cảnh báo Falco cho sẵn → tìm Pod bằng `crictl`, ghi file, xoá |
| 8 | ckad9999 | MS | 8 | Istio mTLS không có tác dụng ở `pay`. Lỗi: nhãn `istio-injection=enable` sai; PeerAuthentication `PERMISSIVE`; DestinationRule `tls.mode: DISABLE` |
| 9 | ckad9988 | CH | 4 | Tìm mọi subject đọc được Secret ở `vault`, gỡ trừ SA `vault-agent` |
| 10 | ckad9988 | SH | 4 | Bỏ setuid khỏi binary không nằm trong danh sách cho phép trên `cluster2-worker` |
| 11 | ckad9988 | SH | 8 | Deployment dùng seccomp Localhost không chạy. Lỗi: profile nằm sai thư mục trên node; đường dẫn `localhostProfile` sai; JSON có `defaultAction` sai; thêm yêu cầu chặn `unshare` |
| 12 | ckad9988 | RT | 4 | Audit log quá nhiều: bỏ event `get/update leases` của `system:nodes`, giữ phần còn lại |
| 13 | ckad9988 | RT | 8 | Falco không báo rule tự viết. Lỗi: thư mục rule không nằm trong `rules_files`; điều kiện dùng `evt.type = open` thay vì `open, openat`; `priority` của falco.yaml cao hơn priority của rule. Sau đó scale Pod xấu về 0 |
| 14 | ckad9988 | CH | 8 | API ai cũng đọc được. Lỗi: `--authorization-mode=AlwaysAllow`; ClusterRoleBinding cho `system:unauthenticated`; thiếu `NodeRestriction` |
| 15 | ckad9977 | CS | 4 | Chọn binary kubelet đúng sha512 trong 3 bản |
| 16 | ckad9977 | SC | 4 | `bom` SPDX JSON cho image, `bom document outline` tìm phiên bản gói |
| 17 | ckad9977 | SC | 4 | `kubesec` quét Deployment đang chạy, sửa tới điểm ≥ 5 |
| 18 | ckad9977 | CH | 4 | Nâng cấp dở dang trên `cluster3-worker`: kubeadm đã 1.37.0, kubelet còn 1.36.7, node vẫn cordoned → hoàn tất |
| 19 | ckad9977 | RT | 4 | Thu chứng cứ: tìm container có `/tmp/.cache/payload.sh`, ghi sha256, xoá Pod |
| 20 | ckad9977 | MS | 4 | Mã hoá thêm `configmaps` at rest, mã hoá lại ConfigMap cũ |

## cks-006 · khó hơn đề thật · 20 câu

| # | Host | Mảng | % | Nội dung |
|---|---|---|---|---|
| 1 | ckad9999 | CS | 4 | Egress lockdown `payments`: chỉ Service `api` cùng namespace và CoreDNS |
| 2 | ckad9999 | MS | 4 | Secret `immutable: true` + projected volume (Secret, ConfigMap, downwardAPI) mode 0440 |
| 3 | ckad9999 | MS | 4 | User namespace: Pod `hostUsers: false`, UID 0 trong Pod không phải root trên node |
| 4 | ckad9999 | SC | 4 | Trivy: đếm CVE CRITICAL của image mọi Pod ở namespace nhãn `scan=weekly`, ghi file |
| 5 | ckad9999 | SC | 4 | Chọn tag image không còn CRITICAL có bản sửa (`--ignore-unfixed`), cập nhật Deployment |
| 6 | ckad9999 | RT | 4 | Rule Falco bắt kết nối ra cổng 4444, tìm Deployment, scale 0 |
| 7 | ckad9999 | CH | 4 | Role cho `bind`/`escalate` → bỏ hai verb, giữ phần còn lại |
| 8 | ckad9999 | SC | 8 | ImagePolicyWebhook làm apiserver không lên. Lỗi: đường dẫn `--admission-control-config-file` sai; kubeconfig trong cấu hình trỏ sai file; `defaultAllow: true` |
| 9 | ckad9988 | CS | 8 | Ingress HTTPS `secure` không chạy. Lỗi: Secret kiểu Opaque với khoá `cert`/`key`; host TLS khác host rule; tên port backend sai; bắt redirect HTTPS |
| 10 | ckad9988 | SH | 4 | Gỡ gói cung cấp dịch vụ thừa trên `cluster2-worker` |
| 11 | ckad9988 | SH | 4 | Pod ở `isolated` chỉ ra được dải Pod/Service của cluster, không ra Internet, DNS vẫn chạy |
| 12 | ckad9988 | SH | 4 | Đóng cổng read-only 10255 và debugging handlers của kubelet `cluster2-worker` |
| 13 | ckad9988 | CH | 4 | CSR đang chờ: từ chối CSR xin group `system:masters`, duyệt CSR hợp lệ |
| 14 | ckad9988 | RT | 8 | Audit làm apiserver không lên. Lỗi: hostPath của policy sai; thư mục log không được mount; level `MetaData` không hợp lệ; Secret phải log ở mức Metadata |
| 15 | ckad9977 | MS | 8 | Pod ở `untrusted` không chạy được gVisor. Lỗi: handler của RuntimeClass khác tên runtime trong containerd; `runtime_type` sai; nhãn node trong `scheduling` sai |
| 16 | ckad9977 | RT | 4 | Audit log: tìm user đã `exec` vào Pod `payroll`, ghi file, gỡ quyền |
| 17 | ckad9977 | RT | 4 | ValidatingAdmissionPolicy bắt `readOnlyRootFilesystem: true` ở namespace nhãn `immutable=true` |
| 18 | ckad9977 | SC | 4 | kube-linter trên Helm chart local, sửa lỗi theo cấu hình cho sẵn |
| 19 | ckad9977 | CH | 8 | ServiceAccount bị lạm dụng. Lỗi: ClusterRoleBinding `cluster-admin` cho group `system:serviceaccounts`; Secret token dài hạn của `deployer`; `deployer` chỉ được patch deployments ở `deploy` |
| 20 | ckad9977 | MS | 4 | Đọc Secret thẳng từ etcd bằng etcdctl, chứng minh đã mã hoá: ghi tiền tố |

## Ma trận phủ (số lần xuất hiện trong 6 đề)

| Kỹ năng curriculum | 001 | 002 | 003 | 004 | 005 | 006 | Tổng |
|---|---|---|---|---|---|---|---|
| NetworkPolicy | 1 | 1 | 2 | 1 | 1 | 2 | 8 |
| CIS / kube-bench | 1 | 1 | 1 | 1 | – | 1 | 5 |
| Ingress TLS | 1 | 1 | 1 | 1 | 1 | 1 | 6 |
| Metadata/endpoint node | – | – | 1 | 1 | – | 1 | 3 |
| Kiểm tra binary | – | – | – | 1 | 1 | – | 2 |
| RBAC tối thiểu | 1 | 1 | 2 | – | 1 | 1 | 6 |
| ServiceAccount | 1 | 1 | – | 1 | – | 1 | 4 |
| Giới hạn truy cập API | 1 | 1 | 1 | 2 | 1 | 1 | 7 |
| Nâng cấp K8s | – | 1 | – | – | 1 | – | 2 |
| Giảm bề mặt OS / IAM node | 1 | 1 | 1 | 1 | 1 | 1 | 6 |
| seccomp | 1 | 1 | 1 | – | 1 | – | 4 |
| Capabilities / user namespace | – | 1 | – | 1 | – | 1 | 3 |
| Pod Security Standards | 1 | 1 | – | 1 | 1 | – | 4 |
| Secret / mã hoá at rest | 1 | 1 | 1 | 1 | 1 | 2 | 7 |
| Sandbox (gVisor) | 1 | 1 | – | – | 1 | 1 | 4 |
| mTLS / Istio | – | – | 1 | 1 | 1 | – | 3 |
| Multi-tenancy | – | – | 1 | – | – | – | 1 (+ NetworkPolicy theo namespace ở 001, 006) |
| Image footprint / Dockerfile | – | 1 | – | 1 | – | – | 2 |
| SBOM | 1 | 1 | 1 | – | 1 | – | 4 |
| Trivy | 1 | 1 | 1 | 1 | 1 | 2 | 7 |
| Registry được phép / admission | 1 | 1 | – | 1 | 1 | 1 | 5 |
| Kubesec / KubeLinter / static | 1 | 1 | 1 | – | 2 | 1 | 6 |
| Falco | 1 | 1 | 1 | 1 | 2 | 1 | 7 |
| Audit log | 1 | 1 | – | 1 | 1 | 2 | 6 |
| Điều tra tiến trình / container | – | 1 | 1 | 1 | 2 | – | 5 |
| Container bất biến | 1 | – | 1 | – | – | 1 | 3 |

Nâng cấp K8s chỉ làm được trên worker (kind chỉ có node v1.37.0): cks-002 nâng từ đầu, cks-005 hoàn tất một lần nâng cấp dở dang.

## Trạng thái 23/12/2026

- cks-001 (17 câu) và cks-002 (20 câu) đã viết xong theo bảng trên và thay hai lab cũ.
- cks-002 Q2: cluster1 dùng profile `ckad`, chấm bằng HTTPS thật. Controller tắt sẵn `ssl-redirect`, nên thí sinh phải tự bật chuyển hướng cho Ingress.
- cks-003 … cks-006: chưa xong. Bản nháp ở `CK-X-backups/2026-12-01_cks-family/wip/`.
