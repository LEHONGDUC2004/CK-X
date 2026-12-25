#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get httproutes.gateway.networking.k8s.io api -n gw6 -o json 2>/dev/null) || fail "HTTPRoute api not found in namespace gw6"
jq -e 'any(.spec.rules[]?; any(.matches[]?; (.path.type // "PathPrefix")=="PathPrefix" and (.path.value=="/api" or .path.value=="/api/") and ((.headers // [])|length)==0) and ((.backendRefs // []) | length==1 and .[0].name=="api-v1" and .[0].port==80) and any(.filters[]?; .type=="URLRewrite" and .urlRewrite.path.type=="ReplacePrefixMatch" and .urlRewrite.path.replacePrefixMatch=="/"))' <<<"$r" >/dev/null \
    || fail "no rule sends /api to api-v1 with the prefix replaced by /"
