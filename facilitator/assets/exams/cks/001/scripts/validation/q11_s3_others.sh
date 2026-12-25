#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API not ready"
[[ $(kubectl auth can-i get secrets/prod-db -n finance --as=system:serviceaccount:ops:metrics-sync 2>/dev/null) == no ]] || fail "culprit still has access"
[[ $(kubectl auth can-i get secrets/prod-cache -n finance --as=system:serviceaccount:ops:report-gen 2>/dev/null) == yes ]] || fail "report-gen lost its access (RoleBinding report-gen-read)"
[[ $(kubectl auth can-i get secrets/prod-db -n staging --as=system:serviceaccount:ops:ledger-sync 2>/dev/null) == yes ]] || fail "ledger-sync lost its access (RoleBinding ledger-sync-read)"
exit 0
