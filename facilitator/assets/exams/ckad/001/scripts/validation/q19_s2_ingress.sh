#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress secure -n secure -o json 2>/dev/null) || fail "Ingress secure not found in namespace secure"
jq -e '(.spec.ingressClassName // .metadata.annotations["kubernetes.io/ingress.class"]) == "traefik"' <<<"$i" >/dev/null || fail "Ingress secure does not use IngressClass traefik"
jq -e 'any(.spec.tls[]?; .secretName=="secure-tls" and any(.hosts[]?; .=="secure.local"))' <<<"$i" >/dev/null || fail "Ingress secure has no TLS entry for secure.local with Secret secure-tls"
for want in /app:app /docs:docs; do
    jq -e --arg p "${want%:*}" --arg s "${want#*:}" 'any(.spec.rules[] | select(.host=="secure.local") | .http.paths[]?; .path==$p and .pathType=="Prefix" and .backend.service.name==$s and (.backend.service.port.number==80 or .backend.service.port.name!=null))' <<<"$i" >/dev/null || fail "Path ${want%:*} (Prefix) does not route to Service ${want#*:} on port 80"
done
