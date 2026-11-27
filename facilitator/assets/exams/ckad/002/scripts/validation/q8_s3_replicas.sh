#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get deploy inventory -n inv-prod -o jsonpath='{.spec.replicas}' 2>/dev/null) || fail "Deployment inventory not found in namespace inv-prod"
[[ $r == 3 ]] || fail "Deployment inventory has $r replicas (expected: 3)"
rollout_ok inventory inv-prod || fail "Deployment inventory rollout is not complete"
