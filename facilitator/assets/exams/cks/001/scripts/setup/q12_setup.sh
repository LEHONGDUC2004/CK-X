#!/bin/bash
# Q12: runsc installed and registered in containerd on cluster2-worker; no RuntimeClass yet.
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
node-exec cluster2-worker <<'EOF' || exit 1
export DEBIAN_FRONTEND=noninteractive
if ! command -v runsc >/dev/null 2>&1; then
  curl -fsSL https://gvisor.dev/archive.key | gpg --dearmor -o /usr/share/keyrings/gvisor-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/gvisor-archive-keyring.gpg] https://storage.googleapis.com/gvisor/releases release main" > /etc/apt/sources.list.d/gvisor.list
  for i in 1 2 3; do apt-get update -qq </dev/null >/dev/null 2>&1 && apt-get install -y -qq runsc </dev/null >/dev/null 2>&1 && break; sleep 5; done
fi
if ! grep -q 'runtimes.runsc' /etc/containerd/config.toml; then
  cat >> /etc/containerd/config.toml <<'TOML'

[plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runsc]
  runtime_type = "io.containerd.runsc.v1"
TOML
  systemctl restart containerd
fi
rm -rf /opt/course/12
command -v runsc >/dev/null
EOF
for _ in $(seq 1 40); do [[ $(kubectl get node cluster2-worker -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null) == True ]] && break; sleep 3; done
kubectl delete runtimeclass gvisor --ignore-not-found >/dev/null 2>&1
kubectl delete namespace sandbox --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace sandbox >/dev/null
for _ in $(seq 1 30); do kubectl -n sandbox get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done
rm -rf /opt/course/12; mkdir -p /opt/course/12
exit 0
