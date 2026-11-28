#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl get job nightly-report -n reports -o json 2>/dev/null) || fail "Job nightly-report not found in namespace reports"
c=$(jq -c '.spec.template.spec.containers[0] | (.command // []) + (.args // [])' <<<"$j")
jq -e 'length>0 and (map(test("(^|/)bash$")) | any | not)' <<<"$c" >/dev/null || fail "the Job still runs bash, which busybox does not have: $c"
grep -q 'report.txt' <<<"$c" || fail "the Job no longer writes /out/report.txt: $c"
