#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy web-v2 -n canary >/dev/null 2>&1 || fail "Deployment web-v2 not found in namespace canary"
r=$(kubectl get deploy web-v1 -n canary -o jsonpath='{.spec.replicas}' 2>/dev/null)
[[ $r == 4 ]] || fail "Deployment web-v1 has $r replicas (must stay 4)"
sel=$(kubectl get svc web -n canary -o json 2>/dev/null | jq -c '.spec.selector')
[[ $sel == '{"app":"web"}' ]] || fail "Service web selector changed to $sel (must stay app=web)"
