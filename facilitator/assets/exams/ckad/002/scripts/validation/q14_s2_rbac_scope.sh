#!/bin/bash
. "$(dirname "$0")/_lib.sh"
as=system:serviceaccount:reports:reporter
for v in get list watch; do
    [[ $(kubectl auth can-i $v pods -n reports --as=$as 2>/dev/null) == yes ]] || fail "ServiceAccount reporter cannot $v pods in namespace reports"
done
[[ $(kubectl auth can-i delete pods -n reports --as=$as 2>/dev/null) == no ]] || fail "ServiceAccount reporter can delete pods (too much access)"
[[ $(kubectl auth can-i create pods -n reports --as=$as 2>/dev/null) == no ]] || fail "ServiceAccount reporter can create pods (too much access)"
[[ $(kubectl auth can-i list configmaps -n reports --as=$as 2>/dev/null) == no ]] || fail "ServiceAccount reporter can list configmaps (too much access)"
[[ $(kubectl auth can-i list secrets -n reports --as=$as 2>/dev/null) == no ]] || fail "ServiceAccount reporter can list secrets (too much access)"
