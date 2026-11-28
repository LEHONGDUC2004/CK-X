#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get deploy catalog -n rollout -o jsonpath='{.spec.progressDeadlineSeconds}' 2>/dev/null) || fail "Deployment catalog not found in namespace rollout"
[[ $p == 60 ]] || fail "progressDeadlineSeconds is $p (expected 60)"
