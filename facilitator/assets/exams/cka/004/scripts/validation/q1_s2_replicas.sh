#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
r=$(kubectl -n autoscale get hpa apache-server -o jsonpath='{.spec.minReplicas}/{.spec.maxReplicas}' 2>/dev/null)
[ "$r" = "1/4" ] && ok "$r" || fail "min/max=$r"
