#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(kubectl get runtimeclass untrusted -o jsonpath='{.handler}' 2>/dev/null)
[ "$v" = "runsc" ] && ok "handler runsc" || fail "RuntimeClass untrusted handler=${v:-missing}"
