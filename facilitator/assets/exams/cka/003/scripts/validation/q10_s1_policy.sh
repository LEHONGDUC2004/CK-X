#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get sts ledger10 -n sts10 -o json 2>/dev/null) || fail "StatefulSet ledger10 not found in namespace sts10"
jq -e '.spec.persistentVolumeClaimRetentionPolicy | .whenDeleted=="Delete" and .whenScaled=="Retain"' <<<"$s" >/dev/null || fail "retention policy is $(jq -c .spec.persistentVolumeClaimRetentionPolicy <<<"$s")"
jq -e '.spec.serviceName=="ledger10" and any(.spec.volumeClaimTemplates[]; .metadata.name=="data" and .spec.storageClassName=="standard" and .spec.resources.requests.storage=="32Mi")' <<<"$s" >/dev/null || fail "ledger10 does not use Service ledger10 and a 32Mi claim template data from standard"
