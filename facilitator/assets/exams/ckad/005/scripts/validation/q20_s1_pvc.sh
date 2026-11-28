#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get pvc report-data -n reports -o json 2>/dev/null) || fail "PVC report-data not found in namespace reports"
sc=$(jq -r '.spec.storageClassName // empty' <<<"$c")
[[ -n $sc ]] && kubectl get storageclass "$sc" >/dev/null 2>&1 || fail "PVC report-data uses StorageClass '$sc', which does not exist"
