#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 20); do
    left=$(kubectl get pods -A --field-selector spec.nodeName=cluster1-worker2 -o json | jq -r '.items[] | select(any(.metadata.ownerReferences[]?; .kind=="DaemonSet" or .kind=="Node") | not) | "\(.metadata.namespace)/\(.metadata.name)"' | tr '\n' ' ')
    [[ -z $left ]] && exit 0; sleep 3
done
fail "Pods still on cluster1-worker2: $left"
