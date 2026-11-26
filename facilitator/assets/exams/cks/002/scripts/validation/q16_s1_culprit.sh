#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
r=$(kubectl -n apps get deploy cache-warmer -o jsonpath='{.spec.replicas}' 2>/dev/null)
[ "$r" = "0" ] && ok "cache-warmer scaled to 0" || fail "cache-warmer replicas=$r"
