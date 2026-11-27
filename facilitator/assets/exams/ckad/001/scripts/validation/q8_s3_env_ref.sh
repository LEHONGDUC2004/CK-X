#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ref=$(kubectl get deploy stg-notes -n notes-stg -o json 2>/dev/null | jq -r '[.spec.template.spec.containers[0].envFrom[]?.configMapRef.name] | map(select(startswith("stg-notes-env")))[0] // empty') || fail "Deployment stg-notes not found in namespace notes-stg"
[[ -n $ref ]] && kubectl get cm "$ref" -n notes-stg >/dev/null 2>&1 || fail "Deployment stg-notes does not load the generated ConfigMap"
rollout_ok stg-notes notes-stg || fail "Deployment stg-notes is not ready"
