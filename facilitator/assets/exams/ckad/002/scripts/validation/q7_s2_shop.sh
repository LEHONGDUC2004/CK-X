#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(helm ls -a -n helm-apps -o json 2>/dev/null | jq -r '.[] | select(.name=="shop") | "\(.chart)|\(.status)"')
[[ $s == 'shop-0.2.0|deployed' ]] || fail "Release shop chart|status = ${s:-missing} (expected: shop-0.2.0|deployed)"
