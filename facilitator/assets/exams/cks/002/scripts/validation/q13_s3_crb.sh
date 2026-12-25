#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
n=$(kubectl get clusterrolebinding -o json 2>/dev/null | ckx_jq '[.items[] | select(.subjects[]? | .name=="system:anonymous")] | length')
[ "$n" = "0" ] && ok "no binding for system:anonymous" || fail "${n:-?} ClusterRoleBinding(s) still bind system:anonymous"
