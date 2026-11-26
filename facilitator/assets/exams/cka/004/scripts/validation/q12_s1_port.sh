#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
v=$(kubectl -n relative get deploy nodeport-deployment -o jsonpath='{.spec.template.spec.containers[?(@.name=="nginx")].ports[?(@.name=="http")].containerPort}' 2>/dev/null)
[ "$v" = "80" ] && ok "http:80" || fail "port http=$v"
