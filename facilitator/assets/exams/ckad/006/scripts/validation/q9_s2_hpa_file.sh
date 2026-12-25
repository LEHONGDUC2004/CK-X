#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/9/hpa.yaml
o=$(kubectl create --dry-run=client -o json -f $f 2>/dev/null) || fail "$f is not a valid manifest"
jq -e '.apiVersion=="autoscaling/v2" and .metadata.name=="api" and .spec.scaleTargetRef.name=="api" and .spec.minReplicas==1 and .spec.maxReplicas==3 and any(.spec.metrics[]?; .resource.name=="cpu" and .resource.target.type=="Utilization" and .resource.target.averageUtilization==70)' <<<"$o" >/dev/null \
    || fail "$f does not describe HPA api with autoscaling/v2 and a 70% CPU utilization target"
kubectl apply --dry-run=server --validate=strict -f $f >/dev/null 2>&1 || fail "$f is rejected by the API server"
