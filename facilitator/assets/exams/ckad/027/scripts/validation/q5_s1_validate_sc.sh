#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
j=$(kubectl get storageclass slow-local -o json 2>/dev/null) || { echo "ERR: StorageClass slow-local not found"; exit 1; }
r=$(echo "$j" | jq -r "[.provisioner, .volumeBindingMode, .reclaimPolicy, (.allowVolumeExpansion // false)] | map(tostring) | join(\" \")")
[ "$r" = "kubernetes.io/no-provisioner WaitForFirstConsumer Retain true" ] || { echo "ERR: provisioner/bindingMode/reclaimPolicy/expansion = $r"; exit 1; }
echo "OK"; exit 0
