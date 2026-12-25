#!/bin/bash
# Q16: Falco on cluster2-worker; three Deployments pinned to that node, one reads /etc/shadow (scripts are base64 on purpose)
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
node-exec cluster2-worker <<'EOF' || exit 1
export DEBIAN_FRONTEND=noninteractive
if ! command -v falco >/dev/null 2>&1; then
  curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | gpg --dearmor --yes -o /usr/share/keyrings/falco-archive-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" > /etc/apt/sources.list.d/falcosecurity.list
  for i in 1 2 3; do
    apt-get update -qq </dev/null >/dev/null 2>&1 && \
    FALCO_FRONTEND=noninteractive FALCO_DRIVER_CHOICE=modern_ebpf apt-get install -y -qq falco </dev/null >/dev/null 2>&1 && break
    sleep 5
  done
fi
systemctl enable --now falco-modern-bpf.service </dev/null >/dev/null 2>&1
for i in $(seq 1 20); do systemctl is-active --quiet falco-modern-bpf && exit 0; sleep 2; done
exit 1
EOF
wait_api
kubectl delete namespace apps --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace apps >/dev/null
a=$(printf 'while true; do wc -l /proc/meminfo >/dev/null; sleep 7; done' | base64 -w0)
b=$(printf 'while true; do head -c 64 /etc/shadow >/dev/null; sleep 6; done' | base64 -w0)
c=$(printf 'while true; do date >> /tmp/ship.log; tail -n 5 /tmp/ship.log >/dev/null; sleep 5; done' | base64 -w0)
for d in metrics-agent:$a cache-warmer:$b log-shipper:$c; do
  n=${d%%:*}; s=${d#*:}
  retry kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $n, namespace: apps}
spec:
  replicas: 1
  selector: {matchLabels: {app: $n}}
  template:
    metadata: {labels: {app: $n}}
    spec:
      terminationGracePeriodSeconds: 2
      nodeSelector: {kubernetes.io/hostname: cluster2-worker}
      containers:
      - name: main
        image: busybox:1.37
        command: ["sh", "-c", "echo $s | base64 -d | sh"]
YAML
done
exit 0
