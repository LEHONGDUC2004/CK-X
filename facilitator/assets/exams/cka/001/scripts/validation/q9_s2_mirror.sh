#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=ping-static-cluster2-control-plane
for _ in $(seq 1 20); do
    s=$(kubectl get pod $p -n default -o json 2>/dev/null | jq -r '"\(.status.phase) \(any(.metadata.ownerReferences[]?; .kind=="Node"))"')
    [[ $s == "Running true" ]] && exit 0; sleep 3
done
fail "mirror Pod $p is '$s' (expected a Running Pod owned by the node)"
