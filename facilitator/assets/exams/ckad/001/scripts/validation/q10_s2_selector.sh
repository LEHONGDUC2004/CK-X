#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy report -n reporting -o json 2>/dev/null | jq -c '.spec.template.spec.nodeSelector') || fail "Deployment report not found in namespace reporting"
[[ $s == '{"disktype":"ssd"}' ]] || fail "Deployment report nodeSelector is $s (expected: disktype=ssd)"
