#!/bin/bash
. "$(dirname "$0")/_lib.sh"
h=$(kubectl get hpa.v2.autoscaling api -n hpa2 -o json 2>/dev/null) || fail "HPA api not found in namespace hpa2"
jq -e '.spec.scaleTargetRef.kind=="Deployment" and .spec.scaleTargetRef.name=="api" and .spec.minReplicas==2 and .spec.maxReplicas==8' <<<"$h" >/dev/null || fail "HPA api does not scale Deployment api between 2 and 8"
jq -e 'any(.spec.metrics[]?; .type=="Resource" and .resource.name=="memory" and .resource.target.type=="Utilization" and .resource.target.averageUtilization==70)' <<<"$h" >/dev/null || fail "HPA api does not target 70% average memory utilization"
