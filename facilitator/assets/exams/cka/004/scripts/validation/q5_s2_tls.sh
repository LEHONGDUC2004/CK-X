#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n gw-migrate get gateway web-gateway -o json 2>/dev/null) || fail "gateway missing"
n=$(echo "$j" | jq '[.spec.listeners[] | select(.protocol=="HTTPS") | select((.tls.mode // "Terminate")=="Terminate") | .tls.certificateRefs[]? | select(.name=="web-tls" and ((.kind // "Secret")=="Secret"))] | length')
[ "$n" -ge 1 ] && ok "TLS terminate with web-tls" || fail "listener tls does not reference Secret web-tls"
