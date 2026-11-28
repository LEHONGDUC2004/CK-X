#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get httproutes.gateway.networking.k8s.io api -n gw6 -o json 2>/dev/null) || fail "HTTPRoute api not found in namespace gw6"
jq -e 'any(.spec.parentRefs[]?; .name=="api-gw") and ((.spec.hostnames // [])|index("api.example.com"))' <<<"$r" >/dev/null || fail "api is not attached to api-gw for api.example.com"
jq -e 'any(.spec.rules[]?; any(.matches[]?; any(.headers[]?; (.type // "Exact")=="Exact" and (.name|ascii_downcase)=="x-version" and .value=="v2")) and ((.backendRefs // []) | length==1 and .[0].name=="api-v2"))' <<<"$r" >/dev/null || fail "no rule sends header x-version: v2 to api-v2"
