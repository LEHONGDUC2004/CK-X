#!/bin/bash
. "$(dirname "$0")/_lib.sh"
g=$(kubectl get gateways.gateway.networking.k8s.io edge -n gw4 -o json 2>/dev/null) || fail "Gateway edge not found in namespace gw4"
jq -e 'any(.spec.listeners[]; .name=="https" and ((.tls.mode // "Terminate")=="Terminate") and any(.tls.certificateRefs[]?; .name=="web-tls"))' <<<"$g" >/dev/null || fail "listener https does not terminate TLS with Secret web-tls"
