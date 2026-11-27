#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy billing -n billing -o json 2>/dev/null) || fail "Deployment billing not found in namespace billing"
n=$(jq '[.spec.template.spec.containers[] | select(.name=="app")
  | ((.env[]? | select(.name=="DB_PASS" and .valueFrom.secretKeyRef.name=="billing-db" and .valueFrom.secretKeyRef.key=="DB_PASS")),
     (.envFrom[]? | select(.secretRef.name=="billing-db" and (.prefix // "")==""))) ] | length' <<<"$d")
[[ $n -ge 1 ]] || fail "Env DB_PASS of container app does not come from Secret billing-db"
