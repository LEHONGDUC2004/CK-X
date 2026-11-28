# Thiết kế họ CKA: cka-001, 002, 003, 005, 006 (+ rà cka-004)

Ngày: 2026-11-28 · Theo `2026-11-27-six-labs-per-exam-design.md`. Sen dặn làm hết họ CKA, không cần xin duyệt.

## Khuôn chung

- Cluster kind kubeadm v1.35.8 như cka-004: `ckad9999`→cluster1 (1 control plane + 2 worker), `ckad9988`→cluster2 (1+1), `ckad9977`→cluster3 (1+1). CNI kindnet (thực thi NetworkPolicy). StorageClass `standard` (local-path).
- Vào node: `ssh <node>` từ server; script dùng `node-exec`.
- Facilitator chạy setup tuần tự theo số câu. Câu làm hỏng control plane là câu **cuối** trên cluster của nó. Check của câu khác không phụ thuộc vào chỗ hỏng đó (ví dụ Pod của check chạy trên control plane, không dùng DNS).
- Đề 1–3: 16 câu, tỷ trọng Troubleshooting 30, Architecture 25, Networking 20, Workloads 15, Storage 10. Đề 5–6: 20 câu, 15 × 4% + 5 câu sửa lỗi nhiều bước × 8%.
- Hạ tầng không có: kubeadm upgrade (node kind không có repo gói), HA control plane. Không ra câu về hai mảng này.

## cka-001 · ngang đề thật · 16 câu

| # | Host | Mảng | % | Nội dung |
|---|---|---|---|---|
| 1 | ckad9999 | Workloads | 5 | Drain `cluster1-worker2` (có DaemonSet, Pod emptyDir), giữ node unschedulable |
| 2 | ckad9999 | Workloads | 5 | Gắn nhãn `disktype=ssd` cho `cluster1-worker`; Deployment chỉ chạy ở đó bằng nodeAffinity |
| 3 | ckad9999 | Networking | 7 | NetworkPolicy egress liên namespace + DNS (kết nối thật) |
| 4 | ckad9999 | Storage | 5 | StorageClass Retain; xoá PVC, PV còn lại ở Released; ghi tên PV |
| 5 | ckad9999 | Storage | 5 | PV local (nodeAffinity `cluster1-worker`) + PVC + Pod ghi dữ liệu |
| 6 | ckad9999 | Troubleshooting | 8 | metrics-server không Ready (thiếu `--kubelet-insecure-tls`): sửa, rồi ghi Pod tốn CPU nhất |
| 7 | ckad9999 | Architecture | 6 | Cài chart Helm từ thư mục local (có CRD), values, upgrade |
| 8 | ckad9999 | Networking | 7 | Gateway API: Gateway + HTTPRoute chia tải theo weight (chấm spec, không có controller) |
| 9 | ckad9988 | Workloads | 5 | Static Pod trên `cluster2-control-plane` |
| 10 | ckad9988 | Architecture | 6 | etcd snapshot + `etcdutl snapshot status` ra file |
| 11 | ckad9988 | Architecture | 6 | User qua CertificateSigningRequest: key, CSR, approve, kubeconfig, Role |
| 12 | ckad9988 | Networking | 6 | Service NodePort cố định, `curl <node>:<port>` |
| 13 | ckad9988 | Troubleshooting | 7 | CoreDNS: Corefile sai domain, tên Service không resolve |
| 14 | ckad9977 | Architecture | 7 | `kubeadm certs check-expiration` ra file; renew cert apiserver, apiserver dùng cert mới |
| 15 | ckad9977 | Troubleshooting | 7 | kubelet `cluster3-worker`: `containerRuntimeEndpoint` sai, service bị disable |
| 16 | ckad9977 | Troubleshooting | 8 | kube-controller-manager không chạy (manifest hỏng): Deployment không tạo Pod |

## cka-002 · ngang đề thật · 16 câu

| # | Host | Mảng | % | Nội dung |
|---|---|---|---|---|
| 1 | ckad9999 | Workloads | 5 | Rollback Deployment về đúng revision theo change-cause |
| 2 | ckad9999 | Workloads | 5 | topologySpreadConstraints: 4 Pod chia đều 2 worker, không lên control plane |
| 3 | ckad9999 | Networking | 7 | Ingress (class `nginx`) hai path + TLS từ file cert (chấm spec) |
| 4 | ckad9999 | Networking | 6 | NetworkPolicy default-deny ingress + cho namespace có nhãn vào một cổng (kết nối thật) |
| 5 | ckad9999 | Storage | 5 | PVC + Deployment mount `subPath`; dữ liệu nằm đúng thư mục trên node |
| 6 | ckad9999 | Troubleshooting | 8 | kube-proxy CrashLoop do ConfigMap sai: Service mới không chạy |
| 7 | ckad9988 | Workloads | 5 | DaemonSet chạy cả control plane, `maxUnavailable: 1` |
| 8 | ckad9988 | Networking | 7 | CoreDNS `hosts`: tên `db.legacy.internal` trỏ IP cố định |
| 9 | ckad9988 | Architecture | 6 | `kubeadm token create` TTL 2h, ghi lệnh join |
| 10 | ckad9988 | Architecture | 6 | ClusterRole aggregation + ClusterRoleBinding cho ServiceAccount |
| 11 | ckad9988 | Architecture | 7 | kubelet `cluster2-worker`: `maxPods: 50`, áp dụng bền |
| 12 | ckad9988 | Troubleshooting | 7 | Pod nhiều container crash: log `--previous` của đúng container ra file, sửa tham số |
| 13 | ckad9977 | Storage | 5 | PV Retain đang Released: làm Available lại và bind PVC mới |
| 14 | ckad9977 | Architecture | 6 | kube-apiserver `--service-node-port-range`, tạo Service NodePort ngoài dải cũ |
| 15 | ckad9977 | Troubleshooting | 7 | containerd trên `cluster3-worker` bị dừng và disable |
| 16 | ckad9977 | Troubleshooting | 8 | kube-scheduler sai image tag: Pod Pending |

## cka-003 · ngang đề thật · 16 câu

| # | Host | Mảng | % | Nội dung |
|---|---|---|---|---|
| 1 | ckad9999 | Workloads | 5 | Taint `cluster1-worker2` + Deployment có toleration chỉ chạy ở đó |
| 2 | ckad9999 | Workloads | 5 | HPA v2 (cài sẵn metrics-server chạy được) |
| 3 | ckad9999 | Networking | 7 | Ingress có `defaultBackend`, `pathType: Exact`, IngressClass mặc định (chấm spec) |
| 4 | ckad9999 | Networking | 6 | Headless Service + StatefulSet: DNS từng Pod (kết nối thật) |
| 5 | ckad9999 | Storage | 5 | Generic ephemeral volume (volumeClaimTemplate trong Pod) |
| 6 | ckad9999 | Architecture | 6 | Cài thành phần bằng Kustomize từ thư mục local, có patch |
| 7 | ckad9988 | Workloads | 5 | PriorityClass + preemption: Pod ưu tiên cao đẩy Pod thấp ra |
| 8 | ckad9988 | Architecture | 6 | ServiceAccount + token dài hạn (Secret) + kubeconfig dùng token |
| 9 | ckad9988 | Architecture | 7 | Scheduler thứ hai `my-scheduler`; Pod dùng `schedulerName` |
| 10 | ckad9988 | Storage | 5 | StatefulSet `volumeClaimTemplates` + `persistentVolumeClaimRetentionPolicy` |
| 11 | ckad9988 | Networking | 7 | CoreDNS stub domain `corp.internal` tới DNS server trong cluster |
| 12 | ckad9988 | Troubleshooting | 7 | Pod Pending: requests quá lớn và nodeSelector sai |
| 13 | ckad9977 | Architecture | 6 | Bật admission plugin `PodNodeSelector` trên kube-apiserver |
| 14 | ckad9977 | Troubleshooting | 7 | kubelet `cluster3-worker` trỏ kubeconfig không tồn tại |
| 15 | ckad9977 | Troubleshooting | 8 | Pod chạy nhưng `kubectl logs` lỗi: tìm bằng crictl trên node |
| 16 | ckad9977 | Troubleshooting | 8 | kube-scheduler `--config` trỏ file không tồn tại |
