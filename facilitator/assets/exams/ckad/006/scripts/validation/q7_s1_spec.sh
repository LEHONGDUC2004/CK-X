#!/bin/bash
. "$(dirname "$0")/_lib.sh"
h=$(kubectl get hpa.v2.autoscaling web -n autoscale -o json 2>/dev/null) || fail "HPA web not found in namespace autoscale"
jq -e '.spec.scaleTargetRef.kind=="Deployment" and .spec.scaleTargetRef.name=="web" and .spec.minReplicas==2 and .spec.maxReplicas==6' <<<"$h" >/dev/null || fail "HPA web does not scale Deployment web between 2 and 6"
jq -e 'any(.spec.metrics[]?; .type=="Resource" and .resource.name=="cpu" and .resource.target.type=="Utilization" and .resource.target.averageUtilization==60)' <<<"$h" >/dev/null || fail "HPA web does not target 60% average CPU utilization"
jq -e '.spec.behavior.scaleDown.stabilizationWindowSeconds==60' <<<"$h" >/dev/null || fail "scale-down stabilization window is $(jq -r '.spec.behavior.scaleDown.stabilizationWindowSeconds // "unset"' <<<"$h") (expected 60)"
