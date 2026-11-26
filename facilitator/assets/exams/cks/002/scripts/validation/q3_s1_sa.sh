#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
v=$(kubectl -n monitoring get sa stats-monitor-sa -o jsonpath='{.automountServiceAccountToken}' 2>/dev/null)
[ "$v" = "false" ] && ok "automount disabled" || fail "automountServiceAccountToken=$v"
