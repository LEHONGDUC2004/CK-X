#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get ds node-agent -n agents >/dev/null 2>&1 || fail "DaemonSet node-agent not found in namespace agents"
nodes=$(kubectl get nodes --no-headers | wc -l)
for _ in $(seq 1 20); do
    [[ $(kubectl get ds node-agent -n agents -o jsonpath='{.status.numberReady}') -eq $nodes ]] && exit 0
    sleep 3
done
fail "DaemonSet node-agent does not have a Ready Pod on each of the $nodes nodes"
