#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get storageclass worker1-only -o json 2>/dev/null) || fail "StorageClass worker1-only not found"
jq -e '.provisioner=="rancher.io/local-path" and .volumeBindingMode=="WaitForFirstConsumer" and any(.allowedTopologies[]?.matchLabelExpressions[]?; .key=="kubernetes.io/hostname" and .values==["cluster1-worker"])' <<<"$s" >/dev/null \
    || fail "worker1-only does not limit volumes to cluster1-worker: $(jq -c '{provisioner,volumeBindingMode,allowedTopologies}' <<<"$s")"
