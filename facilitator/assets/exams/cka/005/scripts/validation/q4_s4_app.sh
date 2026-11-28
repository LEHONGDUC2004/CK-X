#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get httproutes.gateway.networking.k8s.io app -n gw4 -o json 2>/dev/null) || fail "HTTPRoute app not found in namespace gw4"
jq -e '(.spec.parentRefs | length==1 and .[0].name=="edge" and .[0].sectionName=="https") and any(.spec.rules[]?.backendRefs[]?; .name=="web" and .port==80)' <<<"$r" >/dev/null || fail "app is not attached only to listener https with backend web:80"
