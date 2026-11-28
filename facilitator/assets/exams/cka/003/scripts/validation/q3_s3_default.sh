#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress portal -n ing3 -o json 2>/dev/null) || fail "Ingress portal not found in namespace ing3"
jq -e '.spec.defaultBackend.service.name=="fallback" and .spec.defaultBackend.service.port.number==80' <<<"$i" >/dev/null || fail "portal has no default backend fallback:80"
[[ $(jq -r '.spec.ingressClassName // empty' <<<"$i") == nginx ]] || fail "portal got IngressClass '$(jq -r '.spec.ingressClassName // "none"' <<<"$i")' (the default class must be nginx when portal is created)"
