#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod batch-runner -n batch-limits -o json 2>/dev/null) || fail "Pod batch-runner not found in namespace batch-limits"
pod_ready batch-runner batch-limits || fail "Pod batch-runner is not running"
jq -e '.spec.containers[0].resources.limits | .cpu=="500m" and .memory=="256Mi"' <<<"$p" >/dev/null || fail "limits are $(jq -c .spec.containers[0].resources.limits <<<"$p") (expected the highest allowed)"
