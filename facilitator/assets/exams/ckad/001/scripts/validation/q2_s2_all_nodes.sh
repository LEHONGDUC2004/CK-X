#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get ds node-agent -n agents >/dev/null 2>&1 || fail "DaemonSet node-agent not found in namespace agents"
nodes=$(kubectl get nodes --no-headers | wc -l)
d=$(kubectl get ds node-agent -n agents -o jsonpath='{.status.desiredNumberScheduled}')
[[ $d -eq $nodes ]] || fail "DaemonSet node-agent is scheduled on $d of $nodes nodes (the control-plane node is tainted)"
