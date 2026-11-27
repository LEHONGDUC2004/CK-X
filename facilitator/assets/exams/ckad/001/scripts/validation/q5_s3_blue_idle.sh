#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get deploy pay-blue -n payments -o jsonpath='{.spec.replicas}' 2>/dev/null) || fail "Deployment pay-blue was deleted (it must be kept for a rollback)"
[[ $r == 0 ]] || fail "Deployment pay-blue has $r replicas (expected: 0)"
