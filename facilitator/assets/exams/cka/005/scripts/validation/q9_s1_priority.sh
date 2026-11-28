#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy reports -n reports9 -o json 2>/dev/null) || fail "Deployment reports not found in namespace reports9"
[[ $(jq -r '.spec.template.spec.priorityClassName' <<<"$d") == reports-high ]] || fail "reports no longer asks for PriorityClass reports-high"
kubectl get priorityclass reports-high >/dev/null 2>&1 || fail "PriorityClass reports-high does not exist"
