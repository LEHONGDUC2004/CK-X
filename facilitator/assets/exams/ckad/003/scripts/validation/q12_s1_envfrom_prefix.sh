#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy portal-ui -n settings -o json 2>/dev/null) || fail "Deployment portal-ui not found in namespace settings"
# envFrom with prefix, or one env entry per key (what kubectl set env --from --prefix creates)
jq -e '.spec.template.spec.containers[0] |
  any(.envFrom[]?; .configMapRef.name=="app-settings" and .prefix=="APP_")
  or ([.env[]? | select(.valueFrom.configMapKeyRef.name=="app-settings") | "\(.name)=\(.valueFrom.configMapKeyRef.key)"] | (index("APP_THEME=THEME") != null and index("APP_PAGE_SIZE=PAGE_SIZE") != null))' <<<"$d" >/dev/null || fail "portal-ui does not load every key of ConfigMap app-settings with prefix APP_"
