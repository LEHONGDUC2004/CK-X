#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod batch-runner -n batch-limits -o json 2>/dev/null) || fail "Pod batch-runner not found in namespace batch-limits"
jq -e '.spec.containers[0].resources.requests | .cpu=="250m" and .memory=="64Mi"' <<<"$p" >/dev/null || fail "requests are $(jq -c .spec.containers[0].resources.requests <<<"$p") (expected the lowest allowed for those limits)"
