#!/bin/bash
. "$(dirname "$0")/_lib.sh"
h=$(kubectl get hpa.v2.autoscaling api -n legacy9 -o json 2>/dev/null) || fail "HPA api not found in namespace legacy9"
jq -e '.spec.scaleTargetRef.name=="api" and .spec.minReplicas==1 and .spec.maxReplicas==3 and any(.spec.metrics[]?; .resource.name=="cpu" and .resource.target.averageUtilization==70)' <<<"$h" >/dev/null || fail "HPA api does not have 1-3 replicas at 70% CPU"
