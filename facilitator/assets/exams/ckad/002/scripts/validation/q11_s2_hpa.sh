#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get hpa.v2.autoscaling ledger -n ledger -o json 2>/dev/null | jq -r '.spec | "\(.scaleTargetRef.kind)/\(.scaleTargetRef.name)|\(.minReplicas)|\(.maxReplicas)|\([.metrics[]? | select(.resource.name=="cpu") | .resource.target.averageUtilization][0])"') || fail "HPA ledger not found in namespace ledger"
[[ $s == 'Deployment/ledger|1|3|70' ]] || fail "HPA ledger target|min|max|cpu = ${s:-missing} (expected: Deployment/ledger|1|3|70)"
