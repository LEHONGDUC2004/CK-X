#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 12); do
    c=$(kubectl get node cluster2-worker -o jsonpath='{.status.capacity.pods}/{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)
    [[ $c == 50/True ]] && exit 0; sleep 5
done
fail "cluster2-worker reports pods capacity / Ready = $c (expected 50/True)"
