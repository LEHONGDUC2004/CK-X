#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 15); do
    s=$(kubectl get node cluster3-worker -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)
    a=$(node-exec cluster3-worker 'systemctl is-active containerd' 2>/dev/null)
    [[ $s == True && $a == active ]] && exit 0; sleep 5
done
fail "cluster3-worker Ready=$s, containerd $a"
