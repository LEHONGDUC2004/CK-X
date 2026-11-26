#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
v=$(kubectl -n autoscale get hpa apache-server -o json 2>/dev/null | jq -r '.spec.metrics[]? | select(.type=="Resource" and .resource.name=="cpu") | .resource.target.averageUtilization')
[ "$v" = "50" ] && ok "cpu 50%" || fail "cpu target=$v"
