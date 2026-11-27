#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy batch -n quota -o jsonpath='{.spec.template.spec.containers[?(@.name=="worker")].resources.limits.cpu}|{.spec.template.spec.containers[?(@.name=="worker")].resources.limits.memory}' 2>/dev/null) || fail "Deployment batch not found in namespace quota"
[[ $s == '250m|256Mi' ]] || fail "Container worker limits cpu|memory = $s (expected: 250m|256Mi)"
