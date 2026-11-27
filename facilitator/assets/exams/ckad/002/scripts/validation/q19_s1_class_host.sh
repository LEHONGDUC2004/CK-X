#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress shop -n shop -o json 2>/dev/null) || fail "Ingress shop not found in namespace shop"
s=$(jq -r '"\(.spec.ingressClassName // .metadata.annotations["kubernetes.io/ingress.class"] // "")|\([.spec.rules[]?.host] | unique | join(","))"' <<<"$i")
[[ $s == 'traefik|shop.local' ]] || fail "Ingress shop class|hosts = $s (expected: traefik|shop.local)"
