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

## cka-005 · khó hơn đề thật · 20 câu

| # | Host | % | Nội dung |
|---|---|---|---|
| 1 | ckad9999 | 4 | Required anti-affinity, preferred zone |
| 2 | ckad9999 | 4 | Quota needs limits |
| 3 | ckad9999 | 4 | StorageClass allowedTopologies |
| 4 | ckad9999 | 4 | Gateway HTTPS with redirect |
| 5 | ckad9999 | 4 | NetworkPolicy ipBlock except |
| 6 | ckad9999 | 4 | Merge kubeconfigs |
| 7 | ckad9999 | 4 | ClusterRole without Secrets |
| 8 | ckad9999 | 8 | NodePort Service with three faults. Lỗi: the Service selects `app: shop-web`; its targetPort is 8080 while nginx listens on 80; the readiness probe checks `/healthz`, which returns 404 (the app answers `/` and `/ready`). |
| 9 | ckad9999 | 8 | Deployment that creates no Pods. Lỗi: PriorityClass `reports-high` does not exist (ReplicaSet `FailedCreate`); `nodeSelector: kubernetes.io/os: windows` matches no node; image tag `nginx:1.25-alpin`. |
| 10 | ckad9988 | 4 | Static Pod to Deployment |
| 11 | ckad9988 | 4 | Reclaim policy of existing PVs |
| 12 | ckad9988 | 4 | Allow a metrics port |
| 13 | ckad9988 | 4 | kubelet hard eviction |
| 14 | ckad9988 | 8 | Cluster DNS with three faults. Lỗi: Service `kube-dns` selects `k8s-app: kube-dns-v2`; NetworkPolicy `dns-lockdown` allows only Pods of kube-system; CoreDNS has a memory limit of 6Mi and is OOMKilled. |
| 15 | ckad9977 | 4 | etcd snapshot and member list |
| 16 | ckad9977 | 4 | Static Pod with a read-only hostPath |
| 17 | ckad9977 | 4 | Service and Pod CIDR |
| 18 | ckad9977 | 4 | Find a container with crictl |
| 19 | ckad9977 | 8 | kubelet with three faults. Lỗi: the kubelet service is disabled and stopped; `clientCAFile` points at `/etc/kubernetes/pki/ca-old.crt`; `/etc/kubernetes/kubelet.conf` uses port 6444. |
| 20 | ckad9977 | 8 | API server down. Lỗi: `--etcd-servers` uses the peer port 2380; `--tls-cert-file` points at a file that does not exist; kube-scheduler uses `--kubeconfig=/etc/kubernetes/scheduler-old.conf`. |

## cka-006 · khó hơn đề thật · 20 câu

| # | Host | % | Nội dung |
|---|---|---|---|
| 1 | ckad9999 | 4 | PodDisruptionBudget and drain |
| 2 | ckad9999 | 4 | Quota scoped to a PriorityClass |
| 3 | ckad9999 | 4 | Volume permissions with fsGroup |
| 4 | ckad9999 | 4 | HTTPRoute header match and rewrite |
| 5 | ckad9999 | 4 | NetworkPolicy with NotIn |
| 6 | ckad9999 | 4 | Add a CRD version |
| 7 | ckad9999 | 4 | RBAC for logs and exec |
| 8 | ckad9999 | 8 | Rollout stuck on quota, image and probe. Lỗi: the Pod quota of 3 leaves no room for `maxSurge: 1`; image tag `nginx:1.27-alpinee`; the readiness probe checks port 8080. |
| 9 | ckad9999 | 8 | DaemonSet that runs nowhere. Lỗi: no toleration for the control-plane taint; `nodeSelector kubernetes.io/os: linuxx`; `hostPort: 9100` is already taken by node-exporter on every node. |
| 10 | ckad9988 | 4 | NoExecute toleration seconds |
| 11 | ckad9988 | 4 | subPathExpr per Pod |
| 12 | ckad9988 | 4 | dnsConfig of a Pod |
| 13 | ckad9988 | 4 | systemReserved |
| 14 | ckad9988 | 8 | kube-controller-manager with three faults. Lỗi: `--kubeconfig=/etc/kubernetes/controller-manager-old.conf`; `--service-account-private-key-file=/etc/kubernetes/pki/sa-old.key`; image tag `v1.35.80`. |
| 15 | ckad9977 | 4 | etcd status and defrag |
| 16 | ckad9977 | 4 | Static Pod with priority and resources |
| 17 | ckad9977 | 4 | OOMKilled static Pod |
| 18 | ckad9977 | 4 | CA expiry dates |
| 19 | ckad9977 | 8 | kubelet with three faults. Lỗi: containerd is stopped and disabled; the kubelet drop-in starts `/usr/local/bin/kubelet`, which does not exist; `cgroupDriver: cgroupfs` while the node uses systemd. |
| 20 | ckad9977 | 8 | API server restarted again and again. Lỗi: `--etcd-cafile` points at a file that does not exist; `--authorization-mode=Node,RBACX`; the liveness probe checks port 6444, so the kubelet kills a running API server. |

## Cập nhật 23/12/2026 (rà theo curriculum chính thức v1.37)

Các bảng trên là thiết kế ban đầu. Những câu đã đổi:

| Câu | Trước | Bây giờ | Lý do |
|---|---|---|---|
| cka-001 Q10 | etcd snapshot | Nâng cấp worker 1.36.7 → 1.37.0 bằng kubeadm | curriculum có vòng đời cluster, không còn etcd backup |
| cka-004 Q17 | sysctl | cài gói `.deb` + bật service + sysctl | giống câu cri-dockerd của đề thật |
| cka-004 | 80 điểm, Troubleshooting 19% | 100 điểm, đúng tỷ trọng 30/25/20/15/10 | |
| cka-005 Q15 | etcd snapshot + member list | Helm: đưa release hỏng về bản chạy được rồi đổi một giá trị | thiếu Helm |
| cka-006 Q10, Q11 | cluster2 | cluster1 | Q14 làm hỏng controller-manager của cluster2 |
| cka-006 Q15 | etcd status + defrag | Kustomize: cài operator vào namespace khác, tạo CR | thiếu Kustomize và operator |

Hạ worker xuống bản cũ rồi cho thí sinh nâng cấp chạy được trên kind (gói từ pkgs.k8s.io), nên ghi chú "không có kubeadm upgrade" ở phần Khuôn chung không còn đúng với worker. Nâng cấp control plane vẫn chưa có.
