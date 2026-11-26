#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
node-exec cluster2-control-plane "grep -q -- '--kubeconfig=/etc/kubernetes/scheduler.conf' /etc/kubernetes/manifests/kube-scheduler.yaml" || fail "scheduler manifest kubeconfig not fixed"
for i in $(seq 1 6); do
  node-exec cluster2-control-plane 'id=$(crictl ps --name kube-scheduler --state running -q | head -1); [ -n "$id" ] && curl -sk --max-time 3 https://127.0.0.1:10259/livez | grep -q ok' && ok "kube-scheduler running and healthy"
  sleep 5
done
fail "kube-scheduler not running/healthy"
