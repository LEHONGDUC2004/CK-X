#!/bin/bash
. "$(dirname "$0")/_lib.sh"
g=$(kubectl get gateways.gateway.networking.k8s.io edge -n gw4 -o json 2>/dev/null) || fail "Gateway edge not found in namespace gw4"
jq -e '.spec.gatewayClassName=="nginx" and any(.spec.listeners[]; .name=="http" and .protocol=="HTTP" and .port==80 and .hostname=="secure.example.com") and any(.spec.listeners[]; .name=="https" and .protocol=="HTTPS" and .port==443 and .hostname=="secure.example.com")' <<<"$g" >/dev/null || fail "Gateway edge lacks the http (80) or https (443) listener for secure.example.com"
