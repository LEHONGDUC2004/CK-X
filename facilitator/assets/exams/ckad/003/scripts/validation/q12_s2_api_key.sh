#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy portal-ui -n settings -o json 2>/dev/null) || fail "Deployment portal-ui not found in namespace settings"
jq -e '.spec.template.spec.containers[0] |
  any(.env[]?; .name=="API_KEY" and .valueFrom.secretKeyRef.name=="api-key" and .valueFrom.secretKeyRef.key=="KEY")
  or any(.envFrom[]?; .secretRef.name=="api-key" and .prefix=="API_")' <<<"$d" >/dev/null || fail "Env API_KEY of portal-ui does not come from key KEY of Secret api-key"
