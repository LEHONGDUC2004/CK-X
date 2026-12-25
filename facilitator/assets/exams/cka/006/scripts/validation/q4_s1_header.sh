#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get httproutes.gateway.networking.k8s.io api -n gw6 -o json 2>/dev/null) || fail "HTTPRoute api not found in namespace gw6"
jq -e 'any(.spec.parentRefs[]?; .name=="api-gw") and ((.spec.hostnames // [])|index("api.example.com"))' <<<"$r" >/dev/null || fail "api is not attached to api-gw for api.example.com"
# A header-only match has path "/", so the longer /api rule would win: api-v2 needs the header with "/" and with /api.
jq -e '[.spec.rules[]? | select((.backendRefs // []) | length==1 and .[0].name=="api-v2" and .[0].port==80) | .matches[]?
    | select(.method==null and ((.queryParams // [])|length)==0 and ((.headers // [])|length)==1 and (.headers[0] | (.type // "Exact")=="Exact" and (.name|ascii_downcase)=="x-version" and .value=="v2"))
    | select((.path.type // "PathPrefix")=="PathPrefix") | (.path.value // "/")]
    | any(.[]; .=="/") and any(.[]; .=="/api" or .=="/api/")' <<<"$r" >/dev/null || fail "not every request with header x-version: v2 (also under /api) goes to api-v2 port 80"
