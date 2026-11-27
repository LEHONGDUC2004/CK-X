#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get databases.stable.example.com orders-db -n dbs-a -o jsonpath='{.spec.size}' 2>/dev/null) || fail "Database orders-db not found in namespace dbs-a"
[[ $s == 20 ]] || fail "Database orders-db has size $s (expected: 20)"
