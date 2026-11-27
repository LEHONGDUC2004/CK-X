#!/bin/bash
. "$(dirname "$0")/_lib.sh"
l=$(kubectl get limitrange defaults -n team -o json 2>/dev/null) || fail "LimitRange defaults not found in namespace team"
s=$(jq -r '.spec.limits[] | select(.type=="Container") | "\(.defaultRequest.cpu)|\(.defaultRequest.memory)|\(.default.cpu)|\(.default.memory)"' <<<"$l")
[[ $s == '100m|64Mi|200m|128Mi' ]] || fail "LimitRange defaults defaultRequest cpu|mem|default cpu|mem = $s (expected: 100m|64Mi|200m|128Mi)"
