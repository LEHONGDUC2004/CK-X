#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for sa in reporter default; do
  v=$(kubectl -n reports get sa $sa -o jsonpath='{.automountServiceAccountToken}' 2>/dev/null)
  [[ $v == false ]] || fail "ServiceAccount $sa: automountServiceAccountToken=$v"
done
exit 0
