#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress shop -n shop3 -o json 2>/dev/null) || fail "Ingress shop not found in namespace shop3"
p(){ jq -e --arg p "$1" --arg s "$2" --argjson n "$3" 'any(.spec.rules[]? | select(.host=="shop.example.com") | .http.paths[]?; (.path|rtrimstr("/"))==($p|rtrimstr("/")) and .pathType=="Prefix" and .backend.service.name==$s and .backend.service.port.number==$n)' <<<"$i" >/dev/null; }
p /api api 8080 || fail "shop.example.com /api (Prefix) does not go to api:8080"
p / web 80 || fail "shop.example.com / (Prefix) does not go to web:80"
