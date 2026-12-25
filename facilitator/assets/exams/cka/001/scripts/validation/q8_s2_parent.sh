#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get httproutes.gateway.networking.k8s.io app-route -n web8 -o json 2>/dev/null) || fail "HTTPRoute app-route not found in namespace web8"
jq -e 'any(.spec.parentRefs[]?; .name=="web-gw" and (.sectionName//"http")=="http" and (.port//80)==80) and ((.spec.hostnames // [])|index("app.example.com"))' <<<"$r" >/dev/null \
    || fail "app-route is not attached to listener http of web-gw for app.example.com"
