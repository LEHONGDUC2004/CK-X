#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(kubectl get secret smtp -n notify -o jsonpath='{.data.password}' 2>/dev/null | base64 -d)
[[ $v == n3w-pass ]] || fail "key password of Secret smtp is '$v' (expected n3w-pass)"
