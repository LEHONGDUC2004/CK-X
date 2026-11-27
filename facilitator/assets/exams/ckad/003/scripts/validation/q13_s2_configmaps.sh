#!/bin/bash
. "$(dirname "$0")/_lib.sh"
as=system:serviceaccount:audit:auditor
for v in get list update patch; do [[ $(kubectl auth can-i $v configmaps -n audit --as=$as 2>/dev/null) == yes ]] || fail "auditor cannot $v configmaps in namespace audit"; done
[[ $(kubectl auth can-i delete configmaps -n audit --as=$as 2>/dev/null) == no ]] || fail "auditor can delete configmaps (too much access)"
[[ $(kubectl auth can-i update configmaps -n default --as=$as 2>/dev/null) == no ]] || fail "auditor can update configmaps outside namespace audit"
