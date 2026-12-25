#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API not ready"
a=$(kubectl auth can-i get secrets/prod-db -n finance --as=system:serviceaccount:ops:metrics-sync 2>/dev/null)
[[ $a == no ]] || fail "ops:metrics-sync can still read Secret prod-db in finance"
kubectl -n ops get sa metrics-sync >/dev/null 2>&1 || fail "ServiceAccount metrics-sync was deleted (only its access must go)"
exit 0
