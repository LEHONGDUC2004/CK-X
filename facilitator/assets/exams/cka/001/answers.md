# CKA-001 Real-Exam Simulation 1 — Answers

16 tasks, 100%, weighted like the CKA curriculum: Troubleshooting 30, Cluster Architecture 25, Services & Networking 20, Workloads & Scheduling 15, Storage 10. Pass mark of the real exam: 66%.

Kubernetes v1.37, clusters built with kubeadm (kind). Every task names its server: run `ssh <server>` first, each server has its own cluster. From a server, `ssh <node-name>` opens a root shell on a node (`cluster1-control-plane`, `cluster1-worker`, `cluster1-worker2`, `cluster2-control-plane`, `cluster2-worker`, `cluster3-control-plane`, `cluster3-worker`). The answers below use `node-exec <node>` for the same thing.

---

## Question 1: Drain a node (5%)

> Server: `ssh ckad9999`

```bash
kubectl drain cluster1-worker2 --ignore-daemonsets --delete-emptydir-data
```

**Common trap:** `kubectl cordon` only stops new Pods. `drain` also evicts, and needs `--ignore-daemonsets` and `--delete-emptydir-data` here. Do not uncordon: the task says to leave the node in this state.

---

## Question 2: Node affinity (5%)

> Server: `ssh ckad9999`

```bash
kubectl label node cluster1-worker disktype=ssd
kubectl -n ml patch deploy cache -p '{"spec":{"template":{"spec":{"affinity":{"nodeAffinity":{"requiredDuringSchedulingIgnoredDuringExecution":{"nodeSelectorTerms":[{"matchExpressions":[{"key":"disktype","operator":"In","values":["ssd"]}]}]}}}}}}}'
kubectl -n ml rollout status deploy/cache --timeout=120s
```

**Common trap:** `nodeSelector` gives the same placement but the task asks for `requiredDuringSchedulingIgnoredDuringExecution` node affinity.

---

## Question 3: Egress NetworkPolicy with DNS (7%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: checkout-egress, namespace: pay}
spec:
  podSelector: {matchLabels: {app: checkout}}
  policyTypes: [Egress]
  egress:
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: bank}}
      podSelector: {matchLabels: {app: ledger}}
    ports: [{protocol: TCP, port: 8080}]
  - ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
YAML
sleep 5; kubectl -n pay exec checkout -- curl -s -m 5 http://ledger.bank
```

**Common trap:** without the DNS rule, `curl http://ledger.bank` fails on name resolution although the ledger rule is right. A `to` entry with both `namespaceSelector` and `podSelector` means both must match; two separate list entries mean either one, which is too wide.

---

## Question 4: StorageClass with Retain (5%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: {name: retain-sc}
provisioner: rancher.io/local-path
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: reports, namespace: archive}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: retain-sc
  resources: {requests: {storage: 50Mi}}
---
apiVersion: v1
kind: Pod
metadata: {name: writer, namespace: archive}
spec:
  volumes: [{name: data, persistentVolumeClaim: {claimName: reports}}]
  containers: [{name: writer, image: busybox:1.36, command: ["sh", "-c", "echo kept > /data/file.txt; exec sleep 86400"], volumeMounts: [{name: data, mountPath: /data}]}]
YAML
kubectl -n archive wait --for=condition=Ready pod/writer --timeout=120s
PV=$(kubectl -n archive get pvc reports -o jsonpath='{.spec.volumeName}')
kubectl -n archive delete pod writer --grace-period=1
kubectl -n archive delete pvc reports
echo $PV > /opt/course/4/pv.txt
sleep 3; kubectl get pv $PV
```

**Common trap:** with the default reclaim policy `Delete` the PV and its data disappear with the PVC. Read the PV name from the PVC (`.spec.volumeName`) before deleting it.

---

## Question 5: Local PersistentVolume (5%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolume
metadata: {name: fast-pv}
spec:
  capacity: {storage: 100Mi}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: local-storage
  local: {path: /mnt/fast}
  nodeAffinity:
    required:
      nodeSelectorTerms:
      - matchExpressions: [{key: kubernetes.io/hostname, operator: In, values: [cluster1-worker]}]
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: fast-pvc, namespace: fast}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: local-storage
  resources: {requests: {storage: 100Mi}}
---
apiVersion: v1
kind: Pod
metadata: {name: fast-app, namespace: fast}
spec:
  volumes: [{name: html, persistentVolumeClaim: {claimName: fast-pvc}}]
  containers: [{name: web, image: nginx:1.25-alpine, volumeMounts: [{name: html, mountPath: /usr/share/nginx/html}]}]
YAML
kubectl -n fast wait --for=condition=Ready pod/fast-app --timeout=120s
```

**Common trap:** a `local` volume needs `nodeAffinity`. A `hostPath` volume would also mount, but the task asks for a local volume.

---

## Question 6: metrics-server that never becomes ready (8%)

> Server: `ssh ckad9999`

```bash
kubectl -n kube-system logs deploy/metrics-server --tail=5
kubectl -n kube-system patch deployment metrics-server --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
kubectl -n kube-system rollout status deploy/metrics-server --timeout=180s
for i in $(seq 1 30); do kubectl top pod -n load --no-headers 2>/dev/null | grep -q app-b && break; sleep 5; done
kubectl top pod -n load --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > /opt/course/6/top-pod.txt
cat /opt/course/6/top-pod.txt
```

**Common trap:** kind kubelets serve self-signed certificates, so metrics-server needs `--kubelet-insecure-tls` (its logs show `x509: cannot validate certificate`). Write the Pod name, not the Deployment name.

---

## Question 7: Helm chart from a local directory (6%)

> Server: `ssh ckad9999`

```bash
helm install agent /opt/course/7/agent -n monitoring --set replicaCount=2 --set config.level=debug
kubectl apply -f - <<'YAML'
apiVersion: monitoring.example.com/v1
kind: Agent
metadata: {name: node-agent, namespace: monitoring}
spec: {interval: 30s}
YAML
kubectl -n monitoring rollout status deploy/agent --timeout=120s
```

**Common trap:** the chart installs the CRD from `crds/` before the templates. `helm get values agent` shows only what you set: both `replicaCount` and `config.level` must be there.

---

## Question 8: Gateway API weighted route (7%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: web-gw, namespace: web8}
spec:
  gatewayClassName: nginx
  listeners:
  - {name: http, protocol: HTTP, port: 80, hostname: app.example.com}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: app-route, namespace: web8}
spec:
  parentRefs: [{name: web-gw, sectionName: http}]
  hostnames: [app.example.com]
  rules:
  - matches: [{path: {type: PathPrefix, value: /beta}}]
    backendRefs: [{name: app-v2, port: 80}]
  - matches: [{path: {type: PathPrefix, value: /}}]
    backendRefs:
    - {name: app-v1, port: 80, weight: 80}
    - {name: app-v2, port: 80, weight: 20}
YAML
```

**Common trap:** name the listener with `sectionName: http` in `parentRefs` (without it the route attaches to every listener of the Gateway). The more specific `/beta` rule wins over `/` regardless of the order.

---

## Question 9: Static Pod (5%)

> Server: `ssh ckad9988`

```bash
node-exec cluster2-control-plane <<'NODE'
cat > /etc/kubernetes/manifests/ping-static.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: ping-static
  namespace: default
  labels: {app: ping}
spec:
  containers:
  - name: ping
    image: busybox:1.36
    command: ["sh", "-c", "exec sleep 86400"]
YAML
NODE
for i in $(seq 1 30); do kubectl get pod ping-static-cluster2-control-plane 2>/dev/null | grep -q Running && break; sleep 3; done
```

**Common trap:** the static Pod path is `staticPodPath` in `/var/lib/kubelet/config.yaml` (`/etc/kubernetes/manifests`). The mirror Pod gets the node name as suffix: `ping-static-cluster2-control-plane`.

---

## Question 10: Upgrade a worker node with kubeadm (6%)

> Server: `ssh ckad9988`

```bash
kubectl drain cluster2-worker --ignore-daemonsets --delete-emptydir-data --force
ssh cluster2-worker
sed -i 's|/v1.36/|/v1.37/|' /etc/apt/sources.list.d/kubernetes.list    # one repository per minor version
apt-mark unhold kubeadm kubelet
apt-get update
apt-get install -y kubeadm=1.37.0-1.1
kubeadm upgrade node                                                    # worker: updates the kubelet configuration only
apt-get install -y kubelet=1.37.0-1.1
apt-mark hold kubeadm kubelet
systemctl daemon-reload && systemctl restart kubelet
exit
kubectl uncordon cluster2-worker
kubectl get nodes
```

`apt-cache madison kubeadm` lists the exact package versions. When `apt-get` asks about a changed configuration file, keep the current one.

**Common trap:** the repository on the node only offers v1.36. Without changing its URL, `apt-get` reports that version `1.37.0` was not found. Also often forgotten: `systemctl restart kubelet` (the node keeps reporting v1.36.7) and `kubectl uncordon`.

---

## Question 11: User from a CertificateSigningRequest (6%)

> Server: `ssh ckad9988`

```bash
cd /opt/course/11
openssl genrsa -out ana.key 2048
openssl req -new -key ana.key -subj "/CN=ana/O=dev" -out ana.csr
kubectl apply -f - <<YAML
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata: {name: ana}
spec:
  request: $(base64 -w0 ana.csr)
  signerName: kubernetes.io/kube-apiserver-client
  usages: [client auth]
YAML
kubectl certificate approve ana
sleep 3; kubectl get csr ana -o jsonpath='{.status.certificate}' | base64 -d > ana.crt
SERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
kubectl config view --minify --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' | base64 -d > /tmp/cluster2-ca.crt
kubectl --kubeconfig=ana.kubeconfig config set-cluster cluster2 --server=$SERVER --certificate-authority=/tmp/cluster2-ca.crt --embed-certs=true
kubectl --kubeconfig=ana.kubeconfig config set-credentials ana --client-certificate=ana.crt --client-key=ana.key --embed-certs=true
kubectl --kubeconfig=ana.kubeconfig config set-context ana@cluster2 --cluster=cluster2 --user=ana
kubectl --kubeconfig=ana.kubeconfig config use-context ana@cluster2
kubectl -n dev create role pod-reader --verb=get,list,watch --resource=pods
kubectl -n dev create rolebinding ana-pod-reader --role=pod-reader --user=ana
kubectl --kubeconfig=ana.kubeconfig get pods -n dev
```

**Common trap:** `spec.request` is the base64 of the CSR file in one line (`base64 -w0`). `--embed-certs=true` is needed, or the kubeconfig only points at files. The group `dev` from O= is not what the RoleBinding binds: bind the user `ana`. "Nothing else" means exactly `get,list,watch` on pods, in a Role named `pod-reader` bound by `ana-pod-reader`.

---

## Question 12: NodePort Service (6%)

> Server: `ssh ckad9988`

```bash
kubectl -n nodeport expose deployment web --name=web-np --type=NodePort --port=80 --target-port=80
kubectl -n nodeport patch svc web-np --type=json -p '[{"op":"replace","path":"/spec/ports/0/nodePort","value":30111}]'
```

**Common trap:** `kubectl expose` picks a random node port: set `nodePort: 30111` afterwards (or write the Service YAML). The target port is the container port 80.

---

## Question 13: CoreDNS serves the wrong domain (7%)

> Server: `ssh ckad9988`

```bash
kubectl -n kube-system get configmap coredns -o yaml | grep kubernetes
kubectl -n kube-system get configmap coredns -o json | jq '.data.Corefile |= sub("kubernetes cluster.loca in-addr"; "kubernetes cluster.local in-addr")' | kubectl apply -f -
kubectl -n kube-system rollout restart deployment coredns
kubectl -n kube-system rollout status deployment coredns --timeout=120s
```

**Common trap:** the Corefile line reads `kubernetes cluster.loca in-addr.arpa ip6.arpa`. Restarting CoreDNS without fixing the ConfigMap changes nothing.

---

## Question 14: Renew a kubeadm certificate (7%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-control-plane <<'NODE'
kubeadm certs check-expiration | awk '$1=="apiserver"{print $2,$3,$4,$5,$6}' > /opt/cka/apiserver-expiry.txt
cat /opt/cka/apiserver-expiry.txt
kubeadm certs renew apiserver
crictl stop $(crictl ps -q --name kube-apiserver)   # optional: the API server also reloads renewed certificates by itself
NODE
for i in $(seq 1 40); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
```

**Common trap:** write the date before renewing: afterwards `check-expiration` shows the new date. The API server reloads a renewed serving certificate by itself; restarting it (`crictl stop` its container) does no harm.

---

## Question 15: kubelet with the wrong runtime socket (7%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-worker <<'NODE'
systemctl status kubelet --no-pager | head -5
journalctl -u kubelet --no-pager -n 5
sed -i 's#^containerRuntimeEndpoint:.*#containerRuntimeEndpoint: unix:///run/containerd/containerd.sock#' /var/lib/kubelet/config.yaml
systemctl enable --now kubelet
systemctl restart kubelet
NODE
for i in $(seq 1 30); do kubectl get node cluster3-worker | grep -qw Ready && break; sleep 3; done
```

**Common trap:** `containerRuntimeEndpoint` in `/var/lib/kubelet/config.yaml` points at a CRI-O socket. `systemctl start` fixes it until the next reboot: the service must also be enabled.

---

## Question 16: kube-controller-manager down (8%)

> Server: `ssh ckad9977`

```bash
kubectl -n kube-system get pods | grep controller-manager
node-exec cluster3-control-plane <<'NODE'
crictl ps -a --name kube-controller-manager | head -3
grep -- --kubeconfig /etc/kubernetes/manifests/kube-controller-manager.yaml
sed -i 's#--kubeconfig=/etc/kubernetes/controller-manager.conf.old#--kubeconfig=/etc/kubernetes/controller-manager.conf#' /etc/kubernetes/manifests/kube-controller-manager.yaml
NODE
for i in $(seq 1 40); do kubectl -n recover get deploy recover 2>/dev/null | grep -q '2/2' && break; sleep 3; done
```

**Common trap:** a Deployment without a ReplicaSet means the controller-manager is not working. Its static Pod manifest refers to `/etc/kubernetes/controller-manager.conf.old`. Use `crictl ps -a` and `crictl logs` on the node.
