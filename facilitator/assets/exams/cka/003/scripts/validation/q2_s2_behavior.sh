#!/bin/bash
. "$(dirname "$0")/_lib.sh"
h=$(kubectl get hpa.v2.autoscaling api -n hpa2 -o json 2>/dev/null) || fail "HPA api not found in namespace hpa2"
jq -e '.spec.behavior.scaleUp.policies as $p | ($p // []) | length>0 and all(.type=="Pods" and .value<=2 and .periodSeconds>=60) and any(.value==2 and .periodSeconds==60)' <<<"$h" >/dev/null \
    || fail "scale-up policies are $(jq -c .spec.behavior.scaleUp <<<"$h") (expected at most 2 Pods per 60s)"
