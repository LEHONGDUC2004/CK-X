#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
t=$(kubectl -n autoscale get hpa apache-server -o jsonpath='{.spec.scaleTargetRef.kind}/{.spec.scaleTargetRef.name}' 2>/dev/null)
[ "$t" = "Deployment/apache-server" ] && ok "$t" || fail "scaleTargetRef=$t"
