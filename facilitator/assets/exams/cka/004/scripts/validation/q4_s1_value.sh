#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
v=$(kubectl get priorityclass high-priority -o jsonpath='{.value}' 2>/dev/null)
[ "$v" = "999999" ] && ok "value $v" || fail "value=$v (expected 999999)"
