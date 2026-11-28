# Thiết kế họ CKAD: ckad-001, 003, 004, 005, 006

Ngày: 2026-11-27 · Theo `2026-11-27-six-labs-per-exam-design.md`.

Sen dặn tự làm hết ("tự làm mọi thứ, đảm bảo mai có đề để luyện"), nên bản này được triển khai luôn, không chờ duyệt. Sen sửa sau nếu cần.

## Khuôn chung (giống ckad-002)

- 3 server (k3d): `ckad9999`→cluster1 (1 worker), `ckad9988`→cluster2, `ckad9977`→cluster3.
- Mỗi câu ghi `Use: ssh` (không ghi `Task weight`, đề thật đã bỏ từ 2024); file nằm ở `/opt/course/<n>/`; namespace do setup tạo.
- Check dùng `_lib.sh` (fail, probe, rollout_ok, pod_ready, live_pods).
- Vòng test mỗi câu:
  - chưa làm gì = 0;
  - đáp án = đủ điểm;
  - lỗi điển hình mất đúng phần ghi sẵn;
  - dạng làm khác (nếu có) vẫn đủ điểm.
- Image chỉ dùng `nginx:1.25-alpine`, `nginx:1.26-alpine`, `busybox:1.36`, `postgres:16-alpine`, `curlimages/curl:8.11.0`.
- Tỷ trọng mỗi đề: Build 20, Deploy 20, Observ. 15, Env 25, Net 20.

## Ma trận phủ (mỗi kỹ năng ≥2 lần trong 6 đề)

| Kỹ năng | 001 | 002 | 003 | 004 | 005 | 006 |
|---|---|---|---|---|---|---|
| Image build/save/run | ✓ | ✓ | ✓ | | ✓ | |
| Job / CronJob | ✓ | ✓ | | ✓ | | ✓ |
| DaemonSet / StatefulSet | ✓ | | ✓ | | ✓ | |
| Multi-container (sidecar, init, adapter) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| PV/PVC, emptyDir | | ✓ | ✓ | ✓ | | ✓ |
| Blue/green, canary | ✓ | ✓ | | ✓ | ✓ | |
| Rolling update, rollback | ✓ | ✓ | ✓ | | ✓ | ✓ |
| Helm | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Kustomize | ✓ | ✓ | | ✓ | | ✓ |
| Probes | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Logs, top, events, debug | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| API deprecations | | ✓ | ✓ | | | ✓ |
| ConfigMap / Secret | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| SA / RBAC | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Requests, limits, quota, LimitRange | ✓ | ✓ | | ✓ | ✓ | ✓ |
| securityContext, capabilities | ✓ | ✓ | ✓ | | ✓ | ✓ |
| CRD / custom resources | ✓ | ✓ | | ✓ | | ✓ |
| NetworkPolicy | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Services (ClusterIP, NodePort, headless) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Ingress (paths, TLS) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |

## ckad-001 · ngang đề thật · 19 câu

| # | Host | Mảng | % | Trạng thái ban đầu | Thí sinh phải | Chấm |
|---|---|---|---|---|---|---|
| 1 | ckad9988 | Build | 5 | `/opt/course/1/` có Dockerfile dùng `ARG VERSION` | build `report-gen:2.1` với `--build-arg VERSION=2.1`, gắn thêm tag `report-gen:latest`, `docker save` cả hai tag ra một tar, chạy container `report-gen` | label/ENV trong image; tar có 2 tag; container chạy |
| 2 | ckad9999 | Build | 5 | ns trống | DaemonSet `node-agent` (busybox) chạy trên **mọi** node, kể cả control-plane (đã bị taint) | 1 Pod mỗi node, Ready |
| 3 | ckad9977 | Build | 5 | ns trống | Job `crunch`: `completions: 6`, `parallelism: 2`, `backoffLimit: 1`, `ttlSecondsAfterFinished: 600` | field; Job Complete 6/6 |
| 4 | ckad9999 | Build | 5 | Pod `legacy` ghi log dạng `key=value` vào file | thêm container adapter `formatter` chuyển log sang JSON ra stdout, chung emptyDir | adapter có; log ra JSON |
| 5 | ckad9988 | Deploy | 6 | `pay-blue` (v1) sau Service `pay` | tạo `pay-green` (v2), chờ Ready, chuyển Service sang green, scale blue về 0 | endpoints chỉ green; blue 0 |
| 6 | ckad9977 | Deploy | 5 | Deployment `cart` | update image, ghi change-cause annotation, rollout xong; ghi `rollout history` vào file | image; annotation; file |
| 7 | ckad9999 | Deploy | 5 | repo Helm local `course`, release `metrics` rev 1→2 (rev 2 hỏng) | rollback `metrics` về rev 1; cài `cache` với values file `/opt/course/7/values.yaml`; lưu `helm get values cache` ra file | revision; values; file |
| 8 | ckad9988 | Deploy | 4 | `/opt/course/8/base` | tạo overlay `staging`: `namePrefix: stg-`, namespace, `configMapGenerator` từ file; apply | object tên `stg-…`; CM có hash suffix và được mount |
| 9 | ckad9977 | Observ. | 5 | Deployment app khởi động chậm (tạo `/tmp/ready` sau 20s) bị liveness kill liên tục | thêm `startupProbe` exec, giữ liveness | không restart; Ready |
| 10 | ckad9999 | Observ. | 5 | Deployment `report` Pending (nodeSelector sai) | ghi lý do (event) vào file; sửa cho chạy | file; Ready |
| 11 | ckad9988 | Observ. | 5 | ns có 4 Deployment, một cái dùng nhiều CPU | ghi tên Pod tốn CPU nhất vào file (`kubectl top`); ghi log container `worker` của Pod đó (`--previous` không cần) | file |
| 12 | ckad9977 | Env | 6 | Deployment `portal` | projected volume gộp ConfigMap + Secret vào `/etc/portal`, đổi tên key bằng `items` | file trong Pod đúng đường dẫn |
| 13 | ckad9999 | Env | 5 | ns `ci` | SA `builder` với `automountServiceAccountToken: false`; Secret token kiểu `kubernetes.io/service-account-token` cho SA; ghi token đã giải mã ra file | SA field; token hợp lệ (`auth can-i --token`) |
| 14 | ckad9988 | Env | 5 | ns trống | tạo LimitRange `defaults` (default/defaultRequest) + ResourceQuota `team-quota`; tạo Pod `probe` không khai resources | Pod nhận giá trị mặc định; quota đúng |
| 15 | ckad9977 | Env | 5 | Deployment `uploader` crash vì không ghi được volume | `runAsUser: 2000`, `runAsGroup: 3000`, `fsGroup: 3000` | id trong Pod; ghi file được; Ready |
| 16 | ckad9999 | Env | 4 | CRD `databases.stable.example.com` + 3 CR ở 2 ns | ghi danh sách mọi CR (ns/name) vào file; đổi `spec.size` của `orders-db`; xoá CR `tmp-db` | file; spec; không còn tmp-db |
| 17 | ckad9988 | Net | 7 | ns `team-a`, `team-b`, `monitoring` có Pod | NetworkPolicy `allow-monitoring`: chỉ Pod `role=scraper` **trong** ns `monitoring` được vào `team-a` cổng 9090 (bẫy AND/OR) | kết nối thật |
| 18 | ckad9977 | Net | 6 | Service `ledger` dùng `targetPort` tên sai; cần headless `ledger-headless` | sửa targetPort tên; tạo headless Service | endpoints; DNS trả IP Pod |
| 19 | ckad9999 | Net | 7 | Secret TLS có sẵn trong `/opt/course/19/` | Ingress `secure` (traefik) với TLS cho `secure.local`, hai path | spec; curl HTTPS qua Traefik (`-k`, Host/SNI) |

## ckad-003 · ngang đề thật · 19 câu

| # | Host | Mảng | % | Trạng thái ban đầu | Thí sinh phải | Chấm |
|---|---|---|---|---|---|---|
| 1 | ckad9977 | Build | 5 | Dockerfile build lỗi (COPY sai đường dẫn) | sửa, build `inventory-api:1.0`, chạy với `-p 8080:80`, ghi `curl localhost:8080` ra file | image; container; file |
| 2 | ckad9999 | Build | 5 | ns trống | StatefulSet `kv` 3 replica + headless Service `kv` + volumeClaimTemplates 100Mi | 3 Ready; 3 PVC Bound; `kv-0.kv` resolve |
| 3 | ckad9988 | Build | 5 | Deployment `api` khởi động trước khi `db` sẵn sàng | thêm initContainer `wait-for-db` chờ DNS `db` | spec; Pod Ready |
| 4 | ckad9977 | Build | 5 | ns trống | PV tĩnh `archive-pv` (hostPath, `manual`), PVC `archive-pvc` bind đúng PV, Pod ghi file | bind đúng PV; file trong Pod |
| 5 | ckad9988 | Deploy | 6 | Deployment `catalog` | pause rollout → đổi image và resources → resume; đúng 1 revision mới | template; số revision |
| 6 | ckad9999 | Deploy | 5 | chart ở thư mục local `/opt/course/6/chart` | `helm template` ra file với values; install từ thư mục; upgrade `--reuse-values` đổi một giá trị | file; values; revision |
| 7 | ckad9977 | Deploy | 5 | Deployment dùng PVC RWO kẹt rollout | đổi strategy `Recreate`, rollout image mới | strategy; rollout xong |
| 8 | ckad9988 | Deploy | 4 | repo Helm local | ghi danh sách version của chart ra file; cài version cũ chỉ định | file; chart version |
| 9 | ckad9999 | Observ. | 5 | app chỉ trả 200 khi có header | readiness httpGet `/ready` 8080 với `httpHeaders` | spec; Ready |
| 10 | ckad9977 | Observ. | 5 | Deployment CrashLoop vì sai tham số | ghi dòng log lỗi (`--previous`) ra file; sửa; ghi các event Warning ra file | file; Ready |
| 11 | ckad9988 | Observ. | 5 | manifest Ingress `networking.k8s.io/v1beta1` + PDB `policy/v1beta1` | chuyển sang v1 (đổi cả cấu trúc backend), apply | object v1; file hợp lệ |
| 12 | ckad9999 | Env | 6 | Deployment + ConfigMap + Secret | `envFrom` ConfigMap với prefix `APP_`, một key Secret làm env; đổi ConfigMap rồi `rollout restart` | env trong Pod |
| 13 | ckad9988 | Env | 5 | SA có sẵn | ClusterRole `ns-reader` + ClusterRoleBinding; Role sửa ConfigMap trong một ns | `auth can-i` |
| 14 | ckad9977 | Env | 5 | app ghi `/tmp` | readOnlyRootFilesystem + emptyDir cho `/tmp`, `seccompProfile: RuntimeDefault`, non-root | spec; Ready; ghi được /tmp |
| 15 | ckad9999 | Env | 5 | Deployment `vault-client` | projected SA token audience `vault`, 3600s, mount `/var/run/vault` | file token; `aud` = vault |
| 16 | ckad9988 | Env | 4 | ConfigMap đang dùng | tạo ConfigMap `immutable` mới, chuyển Deployment sang | immutable; Pod dùng giá trị mới |
| 17 | ckad9977 | Net | 7 | ns `frontend`, `backend` | egress policy: `client` chỉ tới `api.backend:8080` + DNS | kết nối thật |
| 18 | ckad9999 | Net | 6 | Deployment `chat` | Service NodePort cổng cố định + ClusterIP `sessionAffinity: ClientIP` | spec; endpoints; curl |
| 19 | ckad9988 | Net | 7 | 3 backend | Ingress 2 host + catch-all `fallback` (rule không host, hoặc Ingress `multi-default` chỉ có `defaultBackend`, vì Traefik bỏ qua `defaultBackend` khi Ingress có rules), pathType Exact và Prefix | curl theo host/path |

## ckad-004 · ngang đề thật · 19 câu

Cùng khuôn với ckad-001. Kịch bản khác hẳn ba đề kia, dựa trên các ô của ma trận phủ.

| # | Host | Mảng | % | Trạng thái ban đầu | Thí sinh phải | Chấm |
|---|---|---|---|---|---|---|
| 1 | ckad9977 | Build | 5 | ns `ops` trống | CronJob `cleanup`: lịch thứ Hai 01:30, `concurrencyPolicy: Forbid`, `startingDeadlineSeconds: 120`, history 2/1, Job `activeDeadlineSeconds: 60`; chạy tay ngay một Job `cleanup-now` từ CronJob | field; `cleanup-now` Complete, cùng template |
| 2 | ckad9999 | Build | 5 | ns `docs` trống | Deployment `docs` 2 replica: init `render` ghi `index.html` chứa tên Pod (downward API `metadata.name`) vào emptyDir, nginx phục vụ từ emptyDir đó | spec; curl từng Pod trả đúng tên Pod của nó |
| 3 | ckad9988 | Build | 5 | ns `shared` trống | PVC `shared-pvc` 100Mi; Pod `writer` ghi log vào `/data`; Pod `reader` mount cùng PVC **readOnly** tại `/in` và `tail -f` | PVC Bound; mount readOnly; log `reader` có dòng mới |
| 4 | ckad9977 | Build | 5 | Pod `ledger-api` chạy từ `/opt/course/4/pod.yaml` | chuyển thành Deployment `ledger-api` 3 replica (giữ label, env, port), lưu `/opt/course/4/deploy.yaml`, apply, xoá Pod cũ | file là Deployment; 3 Ready; env giữ nguyên; Pod cũ hết |
| 5 | ckad9999 | Deploy | 6 | `shop-v1` 10 replica sau Service `shop` | canary: tổng 10 Pod, 20% là `shop-v2` (image và nội dung khác), không sửa Service | replica 8/2; endpoints đủ 10; curl thấy cả v1 và v2 |
| 6 | ckad9988 | Deploy | 5 | repo Helm local; release `old-cache` ở trạng thái `failed` | `helm upgrade --install` `web` với `-f` và `--set` (hiểu thứ tự ưu tiên); lưu `helm get manifest` ra file; gỡ `old-cache` | values hiệu lực; file; không còn `old-cache` |
| 7 | ckad9977 | Deploy | 5 | base kustomize ở `/opt/course/7/base` | overlay `prod`: `images` đổi tag, `replicas: 3`, `secretGenerator` `db-creds`, patch thêm env từ Secret; lưu `kustomize build` ra file; `apply -k` | file; object có hash suffix; env trong Pod |
| 8 | ckad9999 | Deploy | 4 | Deployment `queue` | strategy `maxSurge: 1`, `maxUnavailable: 0`, `minReadySeconds: 5`, `revisionHistoryLimit: 3`; đổi image sang `nginx:1.26-alpine` | field; rollout xong; image |
| 9 | ckad9988 | Observ. | 5 | Deployment `pinger` restart liên tục (liveness sai cổng) | sửa liveness về đúng cổng app; thêm readiness `httpGet /` | spec; Pod mới không restart sau 40s; Ready |
| 10 | ckad9977 | Observ. | 5 | Pod `vault-agent` (container `app`) | dùng `kubectl debug` thêm ephemeral container busybox nhắm `--target=app`; ghi lệnh của process chính ra file | có ephemeral container target `app`; file chứa `nginx: master process` |
| 11 | ckad9999 | Observ. | 5 | ns `stage` có 3 Deployment, một cái `ImagePullBackOff` | ghi các event `Warning` của ns ra file (sắp theo thời gian); sửa image cho Deployment hỏng | file có event của Pod hỏng; Deployment Ready |
| 12 | ckad9988 | Env | 6 | nginx `gateway` | ConfigMap từ file `default.conf` mount bằng `subPath` vào `/etc/nginx/conf.d/default.conf`; Secret từ env-file nạp bằng `envFrom` | curl trả nội dung cấu hình mới; env trong Pod |
| 13 | ckad9977 | Env | 5 | Deployment `deployer` dùng SA `default`, log báo forbidden | SA `deployer`; Role `get,list,patch` deployments + `watch` pods trong ns `apps`; RoleBinding; gán SA cho Deployment | `auth can-i` đúng (kể cả **không** được delete); Pod dùng SA mới |
| 14 | ckad9999 | Env | 5 | ResourceQuota chặn Deployment `heavy` (0/3 Pod) | đặt requests/limits đúng số đề cho để cả 3 Pod chạy vừa quota; ghi `describe quota` ra file | 3 Ready; resources đúng; file |
| 15 | ckad9988 | Env | 5 | CRD `widgets.shop.example.com` có schema (có enum) | đọc `kubectl explain`, tạo CR `blue-widget` đúng schema; ghi `shortNames` của CRD ra file | CR đúng field; file |
| 16 | ckad9977 | Env | 4 | ns `private` | Secret `docker-registry` `regcred` cho `registry.local:5000`; gắn vào `imagePullSecrets` của SA `default` | type và server trong Secret; SA có `regcred` |
| 17 | ckad9999 | Net | 7 | ns `vault`: Pod `web`, `db`, `other` | default-deny ingress + egress cho cả ns; cho `web`→`db:5432` (egress phía web, ingress phía db) và DNS | kết nối thật: web→db được; other→db bị chặn; web→ngoài ns bị chặn; DNS chạy |
| 18 | ckad9988 | Net | 6 | Pod `legacy-db` không có label; ns `ext` | Service `legacy-db` **không selector** + Endpoints tay trỏ IP Pod cổng 5432; Service `ExternalName` `payments` → `payments.ext.svc.cluster.local` | spec; kết nối thật qua `legacy-db`; DNS CNAME |
| 19 | ckad9977 | Net | 7 | Service `blog` (port tên `http`), `blog-api` (targetPort sai); Ingress `blog-old` hỏng | sửa `blog-api`; Ingress `blog` host `blog.local`: `/` → `blog` theo **tên** port, `/api` Prefix → `blog-api`; xoá `blog-old` | spec; curl hai path; `blog-old` hết |

Đề cũ dojo (ckad-003…022) và upstream (ckad-001) chỉ dùng để lấy ý tưởng. Viết lại theo chuẩn, không chép.

## ckad-005, ckad-006 · khó hơn đề thật · 20–22 câu

- ≥40% trọng số là câu sửa lỗi nhiều bước: một ứng dụng hai, ba tầng bị hỏng ở nhiều chỗ (selector, port, probe, quota, policy…), phải tự tìm.
- Không gợi ý lệnh.
- Mỗi chỗ hỏng chấm riêng, để sửa được một phần thì có điểm một phần.

Bảng câu chi tiết của 003–006 được viết vào file này trước khi bắt đầu đề tương ứng.

Sen dặn làm hết họ CKAD một lượt, không cần xin duyệt (2026-11-28). Khuôn chung của 005 và 006:
- 20 câu: 15 câu thường × 4% và 5 câu sửa lỗi nhiều bước × 8% (40%).
- Mỗi câu sửa lỗi có 3 chỗ hỏng, mỗi chỗ 2 điểm, chấm độc lập ở mức spec. Thêm 2 điểm khi toàn bộ chạy được.
- Đề chỉ nói mục tiêu, không nói chỗ hỏng và không gợi ý lệnh.

### ckad-005 · khó hơn đề thật · 20 câu

| # | Host | % | Nội dung |
|---|---|---|---|
| 1 | ckad9988 | 4 | Dockerfile multi-stage lỗi tên stage; build `site:3.0`; chạy container root fs read-only (phải tự thêm tmpfs) |
| 2 | ckad9999 | 4 | StatefulSet `ledger`: chỉ `ledger-2` lên image mới (partition, đúng thứ tự thao tác) |
| 3 | ckad9977 | 4 | Native sidecar `proxy` phải nhận kết nối trước khi `main` chạy (sidecar + startupProbe) |
| 4 | ckad9999 | 4 | Gắn nhãn node worker; DaemonSet chỉ chạy node đó; in tên node qua Downward API `spec.nodeName` |
| 5 | ckad9988 | 4 | Lịch sử 4 revision, 2 cái hỏng: rollback về revision tốt gần nhất; ghi số revision |
| 6 | ckad9977 | 4 | Tìm release Helm còn dùng chart `api` 0.1.0 trong mọi namespace; nâng lên 0.2.0, giữ values |
| 7 | ckad9999 | 4 | Rollout kẹt: đưa về bản chạy được, `progressDeadlineSeconds: 60`, ghi revision hỏng |
| 8 | ckad9988 | 4 | Liveness timeout quá ngắn với endpoint chậm (CGI busybox); không đổi app, không đổi path |
| 9 | ckad9977 | 4 | Ghi exit code của container crash; sửa bằng ConfigMap có sẵn |
| 10 | ckad9999 | 4 | Pod tốn RAM nhất trong các namespace nhãn `team=data` (có Pod mồi ngoài nhãn); log đúng container |
| 11 | ckad9988 | 4 | Hardening nginx: uid/gid 101, runAsNonRoot, rofs, drop ALL, không leo quyền; phải tự thêm emptyDir |
| 12 | ckad9977 | 4 | RBAC `resourceNames` (một Secret), tạo ConfigMap, list Pod ở namespace khác; không ClusterRoleBinding |
| 13 | ckad9999 | 4 | LimitRange có `maxLimitRequestRatio`: sửa file Pod để nhận limit cao nhất cho phép |
| 14 | ckad9988 | 4 | Secret mount `subPath` không cập nhật: đổi giá trị, mount cả thư mục; checker thử cập nhật thật |
| 15 | ckad9977 | 4 | SA tắt automount token; một Deployment vẫn có token ở cấp Pod, Deployment kia không |
| 16 | ckad9999 | 8 | Shop 3 tầng qua Ingress: selector Service sai, targetPort sai, NetworkPolicy chọn sai nhãn |
| 17 | ckad9988 | 8 | `orders` không khởi động: key ConfigMap sai, tên Secret sai, runAsNonRoot với image root |
| 18 | ckad9977 | 8 | Client liên namespace: tên targetPort lệch, namespaceSelector thiếu nhãn, egress thiếu DNS |
| 19 | ckad9999 | 8 | Blue/green: key ConfigMap sai ở green, readiness sai cổng, Service chọn cả hai màu |
| 20 | ckad9988 | 8 | Job báo cáo: StorageClass PVC sai (phải tạo lại), key Secret sai, lệnh `bash` không có trong image |

### ckad-006 · khó hơn đề thật · 20 câu

| # | Host | % | Nội dung |
|---|---|---|---|
| 1 | ckad9977 | 4 | CronJob có `timeZone`, `concurrencyPolicy: Replace`, 4 completions song song 2; chạy tay |
| 2 | ckad9999 | 4 | Hai init container theo thứ tự (chờ DNS, copy schema); emptyDir `medium: Memory` 16Mi |
| 3 | ckad9988 | 4 | PVC phải bind vào PV nhãn `tier=fast` (không có selector thì binder chọn PV nhỏ hơn là `pv-slow`) |
| 4 | ckad9977 | 4 | Indexed Job 3 Pod; gom log của mọi Pod (bẫy `logs job/` chỉ lấy một Pod) |
| 5 | ckad9999 | 4 | Kustomize: `nameSuffix`, merge ConfigMap generator của base, xoá một env |
| 6 | ckad9988 | 4 | `helm pull --untar`, thêm template ConfigMap, default value, cài từ thư mục local |
| 7 | ckad9977 | 4 | HPA v2 có `behavior`; phải tự thêm CPU request để HPA tính được |
| 8 | ckad9999 | 4 | Ba probe: startup tcp theo tên cổng, liveness http, readiness exec |
| 9 | ckad9988 | 4 | Chuyển `batch/v1beta1` CronJob và `autoscaling/v2beta1` HPA (đổi cấu trúc target) |
| 10 | ckad9977 | 4 | Ghi lý do `OOMKilled` (bẫy `CrashLoopBackOff`); chỉ nâng memory limit |
| 11 | ckad9999 | 4 | Viết CRD từ mô tả: schema required/min/max, printer columns; tạo CR |
| 12 | ckad9988 | 4 | ConfigMap từ thư mục; env từ ConfigMap chưa tồn tại với `optional: true` |
| 13 | ckad9977 | 4 | runAsUser/Group, fsGroup + `fsGroupChangePolicy`, supplementalGroups, seccomp; ghi `id` |
| 14 | ckad9999 | 4 | Role đúng 3 verb; `kubectl create token --duration=2h`; checker giải mã JWT và gọi API |
| 15 | ckad9988 | 4 | Quota đếm object (Pods, ConfigMaps, `services.nodeports`); ghi lỗi khi tạo NodePort |
| 16 | ckad9977 | 8 | Ingress TLS: Secret Opaque sai key, tên Secret sai trong Ingress, tên cổng backend sai |
| 17 | ckad9999 | 8 | Overlay Kustomize lỗi âm thầm: `replicas` sai tên, `images` sai name, `envs` thay vì `files` |
| 18 | ckad9988 | 8 | NetworkPolicy: egress theo cổng Service thay vì cổng Pod, AND rule sai nhãn, rule DNS chọn namespace theo nhãn `name` không tồn tại (kube-router bỏ qua cổng có tên không tồn tại nên không dùng bẫy đó) |
| 19 | ckad9977 | 8 | StatefulSet: `serviceName` lệch, StorageClass không tồn tại (phải tạo lại), readiness sai cổng |
| 20 | ckad9999 | 8 | CronJob không bao giờ chạy: suspend, lịch 31/2, ServiceAccount thiếu cùng quyền list Pod |
