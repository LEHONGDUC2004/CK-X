#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get httproutes.gateway.networking.k8s.io redirect -n gw4 -o json 2>/dev/null) || fail "HTTPRoute redirect not found in namespace gw4"
jq -e '(.spec.parentRefs | length==1 and .[0].name=="edge" and .[0].sectionName=="http") and any(.spec.rules[]?.filters[]?; .type=="RequestRedirect" and .requestRedirect.scheme=="https" and .requestRedirect.statusCode==301)' <<<"$r" >/dev/null || fail "redirect is not attached only to listener http with a 301 redirect to https"
