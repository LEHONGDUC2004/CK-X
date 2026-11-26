#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
# The node keeps reporting Ready for ~50s after its kubelet stops, so the kubelet must be running too
for i in $(seq 1 12); do
  s=$(kubectl get node cluster2-worker -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)
  a=$(node-exec cluster2-worker 'systemctl is-active kubelet' 2>/dev/null)
  [ "$s" = "True" ] && [ "$a" = "active" ] && ok "Ready, kubelet active"
  sleep 5
done
fail "Ready=$s kubelet=$a"
