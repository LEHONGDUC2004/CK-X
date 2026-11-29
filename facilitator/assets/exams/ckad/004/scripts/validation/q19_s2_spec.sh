#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress blog -n blog -o json 2>/dev/null) || fail "Ingress blog not found in namespace blog"
jq -e '(.spec.ingressClassName // .metadata.annotations["kubernetes.io/ingress.class"])=="nginx"' <<<"$i" >/dev/null || fail "Ingress blog does not use IngressClass nginx"
jq -e 'any(.spec.rules[]? | select(.host=="blog.local") | .http.paths[]?; .path=="/" and .pathType=="Prefix" and .backend.service.name=="blog" and .backend.service.port.name=="http")' <<<"$i" >/dev/null || fail "blog.local / (Prefix) does not go to Service blog by port name http"
jq -e 'any(.spec.rules[]? | select(.host=="blog.local") | .http.paths[]?; (.path|rtrimstr("/"))=="/api" and .pathType=="Prefix" and .backend.service.name=="blog-api" and .backend.service.port.number==8080)' <<<"$i" >/dev/null || fail "blog.local /api (Prefix) does not go to Service blog-api port 8080"
