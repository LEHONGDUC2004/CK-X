#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n gw-migrate get gateway web-gateway -o json 2>/dev/null) || fail "gateway web-gateway missing"
[ "$(echo "$j" | jq -r .spec.gatewayClassName)" = "nginx" ] || fail "gatewayClassName not nginx"
n=$(echo "$j" | jq '[.spec.listeners[] | select(.protocol=="HTTPS" and .port==443 and .hostname=="gateway.web.k8s.local")] | length')
[ "$n" -ge 1 ] && ok "HTTPS listener" || fail "no HTTPS/443 listener for gateway.web.k8s.local"
