#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get pvc fast-claim -n fastdata -o json 2>/dev/null) || fail "PVC fast-claim not found in namespace fastdata"
jq -e '.spec.storageClassName=="manual" and .spec.accessModes==["ReadWriteOnce"] and .spec.resources.requests.storage=="100Mi"' <<<"$c" >/dev/null || fail "PVC fast-claim is not 100Mi RWO with StorageClass manual"
for _ in $(seq 1 10); do v=$(kubectl get pvc fast-claim -n fastdata -o jsonpath='{.status.phase} {.spec.volumeName}'); [[ $v == Bound* ]] && break; sleep 3; done
[[ $v == Bound* ]] || fail "PVC fast-claim is not Bound"
t=$(kubectl get pv "${v#* }" -o jsonpath='{.metadata.labels.tier}')
[[ $t == fast ]] || fail "PVC fast-claim is bound to ${v#* } (tier=$t), not to a PV with tier=fast"
