#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy heavy -n heavy -o json 2>/dev/null) || fail "Deployment heavy not found in namespace heavy"
r=$(jq -c '.spec.template.spec.containers[] | select(.name=="heavy") | .resources' <<<"$d")
jq -e '.requests.cpu=="150m" and .requests.memory=="128Mi" and .limits.cpu=="300m" and .limits.memory=="256Mi"' <<<"$r" >/dev/null || fail "container heavy has resources $r"
