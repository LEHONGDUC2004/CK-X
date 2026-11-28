#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress shop -n shop3 -o json 2>/dev/null) || fail "Ingress shop not found in namespace shop3"
jq -e '.spec.ingressClassName=="nginx" and any(.spec.tls[]?; .secretName=="shop-tls" and ((.hosts // [])|index("shop.example.com")))' <<<"$i" >/dev/null || fail "Ingress shop does not use class nginx with TLS shop-tls for shop.example.com"
