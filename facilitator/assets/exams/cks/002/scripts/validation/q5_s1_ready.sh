#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
for i in $(seq 1 12); do
  r=$(kubectl -n restricted-ns get deploy pss-app -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
  [ "${r:-0}" = "2" ] && ok "2/2 ready"
  sleep 5
done
fail "ready=${r:-0}"
