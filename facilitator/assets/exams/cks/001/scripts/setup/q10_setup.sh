#!/bin/bash
# Q10: Falco on cluster2-worker without a package-manager rule; three Deployments in apps pinned to that node, one runs apk.
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
node-exec cluster2-worker <<'EOF' || exit 1
export DEBIAN_FRONTEND=noninteractive
if ! command -v falco >/dev/null 2>&1; then
  curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | gpg --dearmor -o /usr/share/keyrings/falco-archive-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" > /etc/apt/sources.list.d/falcosecurity.list
  for i in 1 2 3; do
    apt-get update -qq </dev/null >/dev/null 2>&1 && \
    FALCO_FRONTEND=noninteractive FALCO_DRIVER_CHOICE=modern_ebpf apt-get install -y -qq falco </dev/null >/dev/null 2>&1 && break
    sleep 5
  done
fi
rm -rf /opt/course/10; mkdir -p /opt/course/10
printf '# Your custom rules!\n' > /etc/falco/falco_rules.local.yaml
rm -f /etc/falco/rules.d/* 2>/dev/null
systemctl enable falco-modern-bpf.service </dev/null >/dev/null 2>&1
systemctl restart falco-modern-bpf.service </dev/null >/dev/null 2>&1
for i in $(seq 1 20); do systemctl is-active --quiet falco-modern-bpf && exit 0; sleep 2; done
exit 1
EOF
kubectl delete namespace apps --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace apps >/dev/null
for _ in $(seq 1 30); do kubectl -n apps get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done
# scripts are base64-encoded on purpose: find the culprit with Falco, not by reading specs
a=$(printf 'while true; do wget --help >/dev/null 2>&1; ls /etc >/dev/null; sleep 6; done' | base64 | tr -d '\n')
b=$(printf 'while true; do date >> /tmp/refresh.log; tail -n 3 /tmp/refresh.log >/dev/null; sleep 5; done' | base64 | tr -d '\n')
c=$(printf 'while true; do apk --version >/dev/null 2>&1; sleep 7; done' | base64 | tr -d '\n')
for d in metrics-pusher:$a cache-refresh:$b inventory-sync:$c; do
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
      nodeName: cluster2-worker
      containers:
      - name: main
        image: alpine:3.20
        command: ["sh", "-c", "echo $s | base64 -d | sh"]
YAML
done
for n in metrics-pusher cache-refresh inventory-sync; do kubectl -n apps rollout status deploy/$n --timeout=120s >/dev/null 2>&1; done
exit 0
