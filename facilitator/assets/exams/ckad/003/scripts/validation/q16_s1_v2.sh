#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get cm rates-v2 -n pricing -o jsonpath='{.immutable}|{.data.RATE}' 2>/dev/null) || fail "ConfigMap rates-v2 not found in namespace pricing"
[[ $s == 'true|1.2' ]] || fail "ConfigMap rates-v2 immutable|RATE = $s (expected: true|1.2)"
