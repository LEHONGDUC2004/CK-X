#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n secure-web get ingress web -o json 2>/dev/null) || fail "ingress web missing"
[ "$(echo "$j" | jq -r .spec.ingressClassName)" = "nginx" ] || fail "ingressClassName not nginx"
echo "$j" | jq -e '.spec.tls[]? | select(.secretName=="web-cert" and (.hosts | index("web.k8s.local") != null))' >/dev/null || fail "tls web-cert for web.k8s.local missing"
echo "$j" | jq -e '.spec.rules[]? | select(.host=="web.k8s.local") | .http.paths[] | select(.path=="/" and .pathType=="Prefix" and .backend.service.name=="web" and .backend.service.port.number==80)' >/dev/null && ok "rule ok" || fail "rule web.k8s.local / -> web:80 missing"
