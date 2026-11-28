#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 10); do v=$(kubectl get pvc restore -n archive13 -o jsonpath='{.status.phase} {.spec.volumeName} {.spec.storageClassName}' 2>/dev/null); [[ $v == "Bound archive-pv manual" ]] && exit 0; sleep 3; done
fail "PVC restore is '$v' (expected Bound to archive-pv with StorageClass manual)"
