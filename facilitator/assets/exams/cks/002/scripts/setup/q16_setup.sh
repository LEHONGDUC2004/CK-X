#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
node-exec cluster2-worker <<'EOF'
export DEBIAN_FRONTEND=noninteractive
curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | gpg --dearmor -o /usr/share/keyrings/falco-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" > /etc/apt/sources.list.d/falcosecurity.list
for i in 1 2 3; do
  apt-get update -qq </dev/null >/dev/null 2>&1 && \
  FALCO_FRONTEND=noninteractive FALCO_DRIVER_CHOICE=modern_ebpf apt-get install -y -qq falco </dev/null >/dev/null 2>&1 && break
  sleep 5
done
systemctl enable --now falco-modern-bpf.service </dev/null >/dev/null 2>&1
EOF
wait_api
kubectl create namespace apps --dry-run=client -o yaml | kubectl apply -f -
# scripts are base64-encoded on purpose: find the culprit with Falco, not by reading specs
a=$(printf 'while true; do wc -l /proc/meminfo >/dev/null; sleep 7; done' | base64 -w0)
b=$(printf 'while true; do head -c 64 /etc/shadow >/dev/null; sleep 6; done' | base64 -w0)
c=$(printf 'while true; do date >> /tmp/ship.log; tail -n 5 /tmp/ship.log >/dev/null; sleep 5; done' | base64 -w0)
for d in metrics-agent:$a cache-warmer:$b log-shipper:$c; do
  n=${d%%:*}; s=${d#*:}
  retry kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata: {name: $n, namespace: apps}
spec:
  replicas: 1
  selector: {matchLabels: {app: $n}}
  template:
    metadata: {labels: {app: $n}}
    spec:
      containers:
      - name: main
        image: busybox:1.37
        command: ["sh", "-c", "echo $s | base64 -d | sh"]
EOF
done
exit 0
