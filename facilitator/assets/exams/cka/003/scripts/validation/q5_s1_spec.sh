#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod scratch -n eph5 -o json 2>/dev/null) || fail "Pod scratch not found in namespace eph5"
jq -e 'any(.spec.volumes[]?; .name=="work" and .ephemeral.volumeClaimTemplate.spec.storageClassName=="standard" and .ephemeral.volumeClaimTemplate.spec.resources.requests.storage=="32Mi" and .ephemeral.volumeClaimTemplate.spec.accessModes==["ReadWriteOnce"])' <<<"$p" >/dev/null \
    || fail "volume work of scratch is not a generic ephemeral volume of 32Mi RWO from standard"
jq -e 'any(.spec.containers[0].volumeMounts[]?; .name=="work" and .mountPath=="/work")' <<<"$p" >/dev/null || fail "volume work is not mounted at /work"
