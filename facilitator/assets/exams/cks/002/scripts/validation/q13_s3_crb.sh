#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
n=$(kubectl get clusterrolebinding -o json 2>/dev/null | jq '[.items[] | select(.subjects[]? | .name=="system:anonymous")] | length')
[ "$n" = "0" ] && ok "no binding for anonymous" || fail "$n ClusterRoleBinding(s) still bind system:anonymous"
