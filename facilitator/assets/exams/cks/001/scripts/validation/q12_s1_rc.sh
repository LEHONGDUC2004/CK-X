#!/bin/bash
. "$(dirname "$0")/_lib.sh"
h=$(kubectl get runtimeclass gvisor -o jsonpath='{.handler}' 2>/dev/null)
[[ $h == runsc ]] || fail "RuntimeClass gvisor missing or handler is '$h'"
exit 0
