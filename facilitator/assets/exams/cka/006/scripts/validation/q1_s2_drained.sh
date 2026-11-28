#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get node cluster1-worker2 -o jsonpath='{.spec.unschedulable}') == true ]] || fail "cluster1-worker2 is still schedulable"
left=$(kubectl get pods -A --field-selector spec.nodeName=cluster1-worker2 -o json | jq -r '.items[] | select(.metadata.deletionTimestamp==null) | select(any(.metadata.ownerReferences[]?; .kind=="DaemonSet" or .kind=="Node") | not) | .metadata.name' | tr '\n' ' ')
[[ -z $left ]] || fail "Pods still on cluster1-worker2: $left"
rollout_ok pay pdb1 || fail "pay does not run 3 Pods"
