#!/bin/bash
. "$(dirname "$0")/_lib.sh"
t=$(kubectl get nodes -o name | wc -l)
for _ in $(seq 1 20); do
    s=$(kubectl get ds log-agent -n logging9 -o jsonpath='{.status.desiredNumberScheduled} {.status.numberReady} {.status.updatedNumberScheduled}' 2>/dev/null)
    [[ $s == "$t $t $t" ]] && exit 0; sleep 3
done
fail "log-agent desired/ready/updated = $s (expected $t on every node)"
