#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get job crunch -n batch -o jsonpath='{.spec.completions}|{.spec.parallelism}|{.spec.backoffLimit}' 2>/dev/null) || fail "Job crunch not found in namespace batch"
[[ $s == '6|2|1' ]] || fail "Job crunch completions|parallelism|backoffLimit = $s (expected: 6|2|1)"
