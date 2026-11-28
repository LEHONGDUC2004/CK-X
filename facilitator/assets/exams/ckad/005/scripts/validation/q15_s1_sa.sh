#!/bin/bash
. "$(dirname "$0")/_lib.sh"
a=$(kubectl get sa restricted -n tokens -o jsonpath='{.automountServiceAccountToken}' 2>/dev/null) || fail "ServiceAccount restricted not found in namespace tokens"
[[ $a == false ]] || fail "ServiceAccount restricted has automountServiceAccountToken '$a' (expected false)"
