#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy batch -n quota -o jsonpath='{.spec.template.spec.containers[?(@.name=="worker")].resources.requests.cpu}|{.spec.template.spec.containers[?(@.name=="worker")].resources.requests.memory}' 2>/dev/null) || fail "Deployment batch not found in namespace quota"
[[ $s == '100m|128Mi' ]] || fail "Container worker requests cpu|memory = $s (expected: 100m|128Mi)"
