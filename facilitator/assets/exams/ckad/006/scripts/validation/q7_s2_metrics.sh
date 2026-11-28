#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get hpa web -n autoscale >/dev/null 2>&1 || fail "HPA web not found in namespace autoscale"
for _ in $(seq 1 30); do
    u=$(kubectl get hpa.v2.autoscaling web -n autoscale -o json | jq -r '[.status.currentMetrics[]? | select(.resource.name=="cpu") | .resource.current.averageUtilization][0] // empty')
    [[ -n $u ]] && exit 0; sleep 5
done
fail "HPA web shows no current CPU utilization (do the Pods request CPU?)"
