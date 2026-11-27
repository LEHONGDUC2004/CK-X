#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy reports -n reports-db -o jsonpath='{.spec.strategy.type}' 2>/dev/null) || fail "Deployment reports not found in namespace reports-db"
[[ $s == Recreate ]] || fail "Deployment reports uses strategy $s (expected: Recreate)"
