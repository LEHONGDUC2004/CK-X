#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get sts kv -n kv -o json 2>/dev/null) || fail "StatefulSet kv not found in namespace kv"
sc=$(jq -r '.spec.volumeClaimTemplates[0].spec.storageClassName // "local-path"' <<<"$s")
[[ $sc == local-path ]] || fail "volumeClaimTemplates use StorageClass $sc (expected local-path)"
for n in 0 1 2; do
    for _ in $(seq 1 10); do p=$(kubectl get pvc data-kv-$n -n kv -o jsonpath='{.status.phase} {.spec.storageClassName}' 2>/dev/null); [[ $p == "Bound local-path" ]] && break; sleep 3; done
    [[ $p == "Bound local-path" ]] || fail "PVC data-kv-$n is '$p' (expected Bound local-path)"
done
