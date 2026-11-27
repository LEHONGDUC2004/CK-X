#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(helm ls -n edge -o json 2>/dev/null | jq -r '.[] | select(.name=="edge") | "\(.chart)|\(.status)"')
[[ $s == 'ingress-lite-1.1.0|deployed' ]] || fail "Release edge chart|status = ${s:-missing} (expected: ingress-lite-1.1.0|deployed)"
