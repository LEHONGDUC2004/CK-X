#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(kubectl get sa builder -n ci -o jsonpath='{.automountServiceAccountToken}' 2>/dev/null) || fail "ServiceAccount builder not found in namespace ci"
[[ $v == false ]] || fail "ServiceAccount builder has automountServiceAccountToken=${v:-unset} (expected: false)"
