#!/bin/bash
. "$(dirname "$0")/_lib.sh"
g=$(kubectl get gateways.gateway.networking.k8s.io web-gw -n web8 -o json 2>/dev/null) || fail "Gateway web-gw not found in namespace web8"
jq -e '.spec.gatewayClassName=="nginx" and any(.spec.listeners[]; .name=="http" and .protocol=="HTTP" and .port==80 and .hostname=="app.example.com")' <<<"$g" >/dev/null \
    || fail "Gateway web-gw has no listener http (HTTP, 80, app.example.com) with GatewayClass nginx"
