#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc shop -n shop8 -o json 2>/dev/null) || fail "Service shop not found in namespace shop8"
l=$(kubectl get deploy shop -n shop8 -o json | jq -c '.spec.template.metadata.labels')
jq -e --argjson l "$l" '(.spec.selector // {} | length>0) and (.spec.selector | to_entries | all(.value==$l[.key]))' <<<"$s" >/dev/null || fail "Service shop selector $(jq -c .spec.selector <<<"$s") does not select the shop Pods"
