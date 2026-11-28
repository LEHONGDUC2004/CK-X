#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get pvc logs-pvc -n logs5 -o json 2>/dev/null) || fail "PVC logs-pvc not found in namespace logs5"
jq -e '.spec.resources.requests.storage=="64Mi" and .spec.accessModes==["ReadWriteOnce"] and .spec.storageClassName=="standard" and .status.phase=="Bound"' <<<"$c" >/dev/null || fail "logs-pvc is not a Bound 64Mi RWO claim of StorageClass standard"
