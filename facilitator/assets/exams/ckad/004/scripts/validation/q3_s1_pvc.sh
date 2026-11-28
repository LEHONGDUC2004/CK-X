#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get pvc shared-pvc -n shared -o json 2>/dev/null) || fail "PVC shared-pvc not found in namespace shared"
jq -e '.spec.resources.requests.storage=="100Mi"' <<<"$c" >/dev/null || fail "PVC requests $(jq -r .spec.resources.requests.storage <<<"$c") (expected 100Mi)"
jq -e '.spec.accessModes==["ReadWriteOnce"]' <<<"$c" >/dev/null || fail "access modes are $(jq -c .spec.accessModes <<<"$c") (expected [ReadWriteOnce])"
jq -e '.spec.storageClassName=="local-path"' <<<"$c" >/dev/null || fail "StorageClass is $(jq -r .spec.storageClassName <<<"$c") (expected local-path)"
for _ in $(seq 1 20); do [[ $(kubectl get pvc shared-pvc -n shared -o jsonpath='{.status.phase}') == Bound ]] && exit 0; sleep 3; done
fail "PVC shared-pvc is not Bound"
