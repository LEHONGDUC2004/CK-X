#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy portal-ui -n settings -o json 2>/dev/null) || fail "Deployment portal-ui not found in namespace settings"
jq -e 'any(.spec.template.spec.containers[0].env[]?; .name=="API_KEY" and .valueFrom.secretKeyRef.name=="api-key" and .valueFrom.secretKeyRef.key=="KEY")' <<<"$d" >/dev/null || fail "Env API_KEY of portal-ui does not come from key KEY of Secret api-key"
