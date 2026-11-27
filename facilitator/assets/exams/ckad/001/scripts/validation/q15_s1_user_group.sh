#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy uploader -n uploads -o json 2>/dev/null | jq -r -f "$(dirname "$0")/q15_sc.jq") || fail "Deployment uploader not found in namespace uploads"
[[ ${s%|*} == '2000|3000' ]] || fail "uploader runAsUser|runAsGroup = ${s%|*} (expected: 2000|3000)"
