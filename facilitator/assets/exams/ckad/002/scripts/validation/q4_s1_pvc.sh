#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get pvc catalog-data -n catalog -o jsonpath='{.spec.resources.requests.storage}|{.spec.accessModes[*]}|{.spec.storageClassName}' 2>/dev/null) || fail "PVC catalog-data not found in namespace catalog"
[[ $s == '1Gi|ReadWriteOnce|local-path' ]] || fail "PVC catalog-data size|accessModes|storageClass = $s (expected: 1Gi|ReadWriteOnce|local-path)"
for _ in $(seq 1 20); do
    [[ $(kubectl get pvc catalog-data -n catalog -o jsonpath='{.status.phase}') == Bound ]] && exit 0
    sleep 3
done
fail "PVC catalog-data is not Bound"
