#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress multi -n multi -o json 2>/dev/null) || fail "Ingress multi not found in namespace multi"
cls='(.spec.ingressClassName // .metadata.annotations["kubernetes.io/ingress.class"]) == "nginx"'
jq -e "$cls" <<<"$i" >/dev/null || fail "Ingress multi does not use IngressClass nginx"
jq -e 'any(.spec.rules[]? | select(.host=="api.local") | .http.paths[]?; .path=="/" and (.pathType=="Prefix" or .pathType=="ImplementationSpecific") and .backend.service.name=="api")' <<<"$i" >/dev/null || fail "api.local / (Prefix) does not route to Service api"
jq -e 'any(.spec.rules[]? | select(.host=="admin.local") | .http.paths[]?; .path=="/dashboard" and .pathType=="Exact" and .backend.service.name=="admin")' <<<"$i" >/dev/null || fail "admin.local /dashboard (Exact) does not route to Service admin"
jq -e '[.spec.rules[]? | select(.host=="admin.local") | .http.paths[]? | select(.path=="/")] as $root
  | any($root[]; (.pathType=="Prefix" or .pathType=="ImplementationSpecific") and .backend.service.name=="fallback")
    or (.spec.defaultBackend.service.name=="fallback" and all($root[]; .backend.service.name=="fallback"))' <<<"$i" >/dev/null || fail "admin.local paths other than /dashboard do not go to Service fallback"
# other hosts: a host-less rule or a default backend on multi, or a separate multi-default Ingress with only a default backend
jq -e 'any(.spec.rules[]? | select((.host // "") == "") | .http.paths[]?; .path=="/" and (.pathType=="Prefix" or .pathType=="ImplementationSpecific") and .backend.service.name=="fallback") or .spec.defaultBackend.service.name=="fallback"' <<<"$i" >/dev/null && exit 0
d=$(kubectl get ingress multi-default -n multi -o json 2>/dev/null) || fail "No catch-all for other hosts: Ingress multi has no host-less rule or default backend to fallback and Ingress multi-default does not exist"
jq -e "$cls and .spec.defaultBackend.service.name==\"fallback\"" <<<"$d" >/dev/null || fail "Ingress multi-default must use IngressClass nginx and have default backend fallback"
