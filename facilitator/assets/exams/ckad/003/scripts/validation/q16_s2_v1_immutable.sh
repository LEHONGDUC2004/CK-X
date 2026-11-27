#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get cm rates-v2 -n pricing >/dev/null 2>&1 || fail "ConfigMap rates-v2 not found in namespace pricing"
s=$(kubectl get cm rates-v1 -n pricing -o jsonpath='{.immutable}|{.data.RATE}' 2>/dev/null) || fail "ConfigMap rates-v1 not found (it must be kept)"
[[ $s == 'true|1.0' ]] || fail "ConfigMap rates-v1 immutable|RATE = $s (expected: true|1.0)"
