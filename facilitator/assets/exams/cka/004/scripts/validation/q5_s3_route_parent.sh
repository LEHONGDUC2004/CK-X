#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n gw-migrate get httproute web-route -o json 2>/dev/null) || fail "httproute web-route missing"
echo "$j" | jq -e '[.spec.parentRefs[] | select(.name=="web-gateway")] | length > 0' >/dev/null || fail "parentRef web-gateway missing"
echo "$j" | jq -e '.spec.hostnames | index("gateway.web.k8s.local") != null' >/dev/null && ok "attached" || fail "hostname missing"
