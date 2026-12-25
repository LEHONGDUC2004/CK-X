#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[ "$(kubectl -n ingress-nginx get configmap ingress-nginx-controller -o jsonpath='{.data.ssl-redirect}')" = "false" ] || fail "the configuration of the ingress controller was changed"
ip=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')
for _ in 1 2 3 4 5 6; do
  out=$(probe curl -si -m 8 --resolve "web.k8s.local:80:$ip" http://web.k8s.local/ 2>&1)
  [[ $out == HTTP/*" 30"[178]* ]] && grep -qi '^location: https://web.k8s.local' <<<"$out" && ok "HTTP is redirected to HTTPS"
  sleep 5
done
fail "http://web.k8s.local is not redirected to HTTPS: $(echo "$out" | head -1 | tr -d '\r')"
