#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
[ "$(kubectl -n apps get deploy cache-warmer -o jsonpath='{.spec.replicas}' 2>/dev/null)" = "0" ] || fail "culprit not handled yet"
for d in metrics-agent log-shipper; do
  r=$(kubectl -n apps get deploy $d -o jsonpath='{.spec.replicas}' 2>/dev/null)
  [ "$r" = "1" ] || fail "$d replicas=$r"
done
ok "others still running"
