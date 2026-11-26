#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n gw-migrate get httproute web-route -o json 2>/dev/null) || fail "httproute missing"
n=$(echo "$j" | jq '[.spec.rules[] | select((.matches == null) or any(.matches[]; ((.path.type // "PathPrefix")=="PathPrefix") and ((.path.value // "/")=="/"))) | .backendRefs[]? | select(.name=="web" and .port==80)] | length')
[ "$n" -ge 1 ] && ok "routes / to web:80" || fail "no rule PathPrefix / -> web:80"
