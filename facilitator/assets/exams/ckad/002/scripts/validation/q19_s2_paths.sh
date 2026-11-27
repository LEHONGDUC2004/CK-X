#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress shop -n shop -o json 2>/dev/null) || fail "Ingress shop not found in namespace shop"
# Backend port may be given as number or as the Service's port name
port_of() { kubectl get svc "$1" -n shop -o json 2>/dev/null | jq -r --arg n "$2" '.spec.ports[] | select((.port|tostring)==$n or .name==$n) | .port'; }
for want in /api:api:8080 /:web:80; do
    IFS=: read -r path svc port <<<"$want"
    b=$(jq -r --arg p "$path" '.spec.rules[] | select(.host=="shop.local") | .http.paths[]? | select(.path==$p and .pathType=="Prefix") | "\(.backend.service.name)|\(.backend.service.port.number // .backend.service.port.name)"' <<<"$i" | head -1)
    [[ ${b%|*} == "$svc" && $(port_of "$svc" "${b#*|}") == "$port" ]] || fail "Path $path (Prefix) does not route to Service $svc port $port (found: ${b:-none})"
done
