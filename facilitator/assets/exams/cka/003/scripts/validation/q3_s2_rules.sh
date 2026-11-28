#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress portal -n ing3 -o json 2>/dev/null) || fail "Ingress portal not found in namespace ing3"
jq -e 'any(.spec.rules[]? | select(.host=="portal.example.com") | .http.paths[]?; .path=="/docs" and .pathType=="Prefix" and .backend.service.name=="docs" and .backend.service.port.number==80)' <<<"$i" >/dev/null || fail "/docs (Prefix) does not go to docs:80"
jq -e 'any(.spec.rules[]? | select(.host=="portal.example.com") | .http.paths[]?; .path=="/status" and .pathType=="Exact" and .backend.service.name=="status" and .backend.service.port.number==80)' <<<"$i" >/dev/null || fail "/status (Exact) does not go to status:80"
