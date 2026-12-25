#!/bin/bash
. "$(dirname "$0")/_lib.sh"
as=system:serviceaccount:audit:auditor
for v in get list watch; do [[ $(kubectl auth can-i $v namespaces --as=$as 2>/dev/null) == yes ]] || fail "auditor cannot $v namespaces cluster-wide"; done
[[ $(kubectl auth can-i delete namespaces --as=$as 2>/dev/null) == no ]] || fail "auditor can delete namespaces (too much access)"
for v in create patch; do [[ $(kubectl auth can-i $v namespaces --as=$as 2>/dev/null) == no ]] || fail "auditor can $v namespaces (too much access)"; done
for r in nodes pods; do [[ $(kubectl auth can-i list $r --as=$as 2>/dev/null) == no ]] || fail "auditor can list $r (too much access)"; done
