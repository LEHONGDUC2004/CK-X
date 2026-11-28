#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy collector -n collect11 -o json 2>/dev/null) || fail "Deployment collector not found in namespace collect11"
v=$(jq -r '.spec.template.spec.containers[0].volumeMounts[]? | select(.name=="out" and .mountPath=="/out") | .subPathExpr // empty' <<<"$d")
[[ $v =~ ^\$\(([A-Za-z_][A-Za-z0-9_]*)\)$ ]] || fail "volume out is not mounted at /out with a subPathExpr like \$(POD_NAME)"
jq -e --arg n "${BASH_REMATCH[1]}" 'any(.spec.template.spec.containers[0].env[]?; .name==$n and .valueFrom.fieldRef.fieldPath=="metadata.name")' <<<"$d" >/dev/null || fail "env ${BASH_REMATCH[1]} does not hold the Pod name (fieldRef metadata.name)"
