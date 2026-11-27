#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress.v1.networking.k8s.io legacy -n legacy-apps -o json 2>/dev/null) || fail "Ingress legacy not found in namespace legacy-apps"
jq -e 'any(.spec.rules[] | select(.host=="legacy.local") | .http.paths[]; .path=="/" and .backend.service.name=="legacy" and (.backend.service.port.number==80))' <<<"$i" >/dev/null || fail "Ingress legacy does not route legacy.local/ to Service legacy port 80"
