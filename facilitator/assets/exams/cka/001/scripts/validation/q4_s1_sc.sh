#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get storageclass retain-sc -o json 2>/dev/null) || fail "StorageClass retain-sc not found"
jq -e '.provisioner=="rancher.io/local-path" and .reclaimPolicy=="Retain" and .volumeBindingMode=="WaitForFirstConsumer" and .allowVolumeExpansion==true' <<<"$s" >/dev/null \
    || fail "retain-sc is $(jq -c '{provisioner,reclaimPolicy,volumeBindingMode,allowVolumeExpansion}' <<<"$s")"
