#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl -n secure-web get ingress web -o json 2>/dev/null) || fail "Ingress web missing"
echo "$j" | jq -e '(.spec.ingressClassName // .metadata.annotations["kubernetes.io/ingress.class"]) == "nginx"' >/dev/null || fail "IngressClass is not nginx"
echo "$j" | jq -e '.spec.tls[]? | select(.secretName=="web-cert")' >/dev/null || fail "no tls section with Secret web-cert"
ip=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}')
for _ in 1 2 3 4 5 6; do
  out=$(probe curl -skv -m 8 --resolve "web.k8s.local:443:$ip" https://web.k8s.local/any/path 2>&1)
  # nginx has no /any/path: its own 404 page proves that every path reaches Service web
  [[ $out == *"subject: CN=web.k8s.local"* && $out == *"nginx/1.27"* ]] && ok "HTTPS reaches Service web with the given certificate"
  sleep 5
done
fail "https://web.k8s.local does not reach Service web with the certificate CN=web.k8s.local"
