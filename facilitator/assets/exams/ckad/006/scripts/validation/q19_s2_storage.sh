#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get sts kv -n kv -o json 2>/dev/null) || fail "StatefulSet kv not found in namespace kv"
sc=$(jq -r '.spec.volumeClaimTemplates[0].spec.storageClassName // "standard"' <<<"$s")
[[ $sc == standard ]] || fail "volumeClaimTemplates use StorageClass $sc (expected standard)"
# Only data-kv-0: with OrderedReady the other claims appear after the probe fault is fixed (s3).
for _ in $(seq 1 10); do p=$(kubectl get pvc data-kv-0 -n kv -o jsonpath='{.status.phase} {.spec.storageClassName}' 2>/dev/null); [[ $p == "Bound standard" ]] && exit 0; sleep 3; done
fail "PVC data-kv-0 is '$p' (expected Bound standard)"
