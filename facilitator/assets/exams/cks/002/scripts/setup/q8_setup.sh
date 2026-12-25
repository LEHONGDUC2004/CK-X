#!/bin/bash
# Q8: gVisor (runsc) installed on cluster1-worker, three Deployments in "server", no RuntimeClass
node-exec cluster1-worker <<'EOF' || exit 1
export DEBIAN_FRONTEND=noninteractive
changed=0
if ! command -v runsc >/dev/null 2>&1; then
  curl -fsSL https://gvisor.dev/archive.key | gpg --dearmor --yes -o /usr/share/keyrings/gvisor-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/gvisor-archive-keyring.gpg] https://storage.googleapis.com/gvisor/releases release main" > /etc/apt/sources.list.d/gvisor.list
  for i in 1 2 3; do apt-get update -qq </dev/null >/dev/null 2>&1 && apt-get install -y -qq runsc </dev/null >/dev/null 2>&1 && break; sleep 5; done
  changed=1
fi
if ! grep -q 'runtimes.runsc' /etc/containerd/config.toml; then
  cat >> /etc/containerd/config.toml <<'TOML'

[plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runsc]
  runtime_type = "io.containerd.runsc.v1"
TOML
  changed=1
fi
[ "$changed" = 1 ] && systemctl restart containerd
command -v runsc >/dev/null
EOF
for i in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
kubectl delete runtimeclass untrusted --ignore-not-found >/dev/null 2>&1
kubectl delete namespace server --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace server >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: api, namespace: server}
spec:
  replicas: 1
  selector: {matchLabels: {app: api}}
  template:
    metadata: {labels: {app: api}}
    spec:
      terminationGracePeriodSeconds: 2
      containers: [{name: api, image: "busybox:1.37", command: ["sleep", "infinity"]}]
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
      terminationGracePeriodSeconds: 2
      containers: [{name: nginx, image: "nginx:1.27-alpine"}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: worker, namespace: server}
spec:
  replicas: 1
  selector: {matchLabels: {app: worker}}
  template:
    metadata: {labels: {app: worker}}
    spec:
      terminationGracePeriodSeconds: 2
      containers: [{name: worker, image: "busybox:1.37", command: ["sleep", "infinity"]}]
YAML
exit 0
