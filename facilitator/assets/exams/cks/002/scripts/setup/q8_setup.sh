#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
node-exec cluster1-worker <<'EOF'
export DEBIAN_FRONTEND=noninteractive
curl -fsSL https://gvisor.dev/archive.key | gpg --dearmor -o /usr/share/keyrings/gvisor-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/gvisor-archive-keyring.gpg] https://storage.googleapis.com/gvisor/releases release main" > /etc/apt/sources.list.d/gvisor.list
for i in 1 2 3; do apt-get update -qq </dev/null >/dev/null 2>&1 && apt-get install -y -qq runsc </dev/null >/dev/null 2>&1 && break; sleep 5; done
grep -q 'runtimes.runsc' /etc/containerd/config.toml || cat >> /etc/containerd/config.toml <<'TOML'

[plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runsc]
  runtime_type = "io.containerd.runsc.v1"
TOML
systemctl restart containerd
EOF
kubectl create namespace server --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: api, namespace: server}
spec:
  replicas: 1
  selector: {matchLabels: {app: api}}
  template:
    metadata: {labels: {app: api}}
    spec:
      containers: [{name: api, image: busybox:1.37, command: ["sleep", "infinity"]}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: frontend, namespace: server}
spec:
  replicas: 1
  selector: {matchLabels: {app: frontend}}
  template:
    metadata: {labels: {app: frontend}}
    spec:
      containers: [{name: nginx, image: nginx:1.27-alpine}]
EOF
exit 0
