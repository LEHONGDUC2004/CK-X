#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pv fast-pv -o json 2>/dev/null) || fail "PersistentVolume fast-pv not found"
jq -e '.spec.local.path=="/mnt/fast" and .spec.storageClassName=="local-storage" and .spec.capacity.storage=="100Mi" and .spec.accessModes==["ReadWriteOnce"] and .spec.persistentVolumeReclaimPolicy=="Retain"' <<<"$p" >/dev/null \
    || fail "fast-pv is not a 100Mi RWO Retain local volume at /mnt/fast with StorageClass local-storage"
jq -e 'any(.spec.nodeAffinity.required.nodeSelectorTerms[]?.matchExpressions[]?; .key=="kubernetes.io/hostname" and .operator=="In" and .values==["cluster1-worker"])' <<<"$p" >/dev/null \
    || fail "fast-pv is not limited to node cluster1-worker"
