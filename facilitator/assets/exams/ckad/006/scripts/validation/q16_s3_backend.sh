#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress shop -n secure16 -o json 2>/dev/null) || fail "Ingress shop not found in namespace secure16"
s=$(kubectl get svc shop -n secure16 -o json 2>/dev/null) || fail "Service shop not found in namespace secure16"
jq -e --argjson s "$s" 'any(.spec.rules[]? | select(.host=="secure.shop.local") | .http.paths[]?; .backend.service.name=="shop"
  and (.backend.service.port as $p | any($s.spec.ports[]; ($p.name != null and .name==$p.name) or ($p.number != null and .port==$p.number))))' <<<"$i" >/dev/null \
    || fail "Ingress shop does not point at an existing port of Service shop: $(jq -c '[.spec.rules[]?.http.paths[]?.backend]' <<<"$i")"
