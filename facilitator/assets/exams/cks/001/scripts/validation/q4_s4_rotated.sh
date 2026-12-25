#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(kubectl -n billing get secret billing-db -o jsonpath='{.data.password}' 2>/dev/null | base64 -d)
[[ $v == "N3w-Pass-2026" ]] || fail "Secret billing-db password is not rotated"
exit 0
