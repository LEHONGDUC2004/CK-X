#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 12); do
    s=$(kubectl get node cluster2-worker -o json 2>/dev/null | jq -r '"\(.status.nodeInfo.kubeletVersion) \(.spec.unschedulable // false) \(.status.conditions[] | select(.type=="Ready") | .status)"')
    [[ $s == "v1.37.0 false True" ]] && break; sleep 5
done
[[ $s == "v1.37.0 false True" ]] || fail "cluster2-worker: version, unschedulable, Ready = $s"
c=$(kubectl get node cluster2-control-plane -o jsonpath='{.status.nodeInfo.kubeletVersion}')
[[ $c == v1.37.0 ]] || fail "cluster2-control-plane runs $c (it must stay at v1.37.0)"
