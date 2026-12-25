#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API not ready"
kubectl -n immutable get pod agent >/dev/null 2>&1 && fail "Pod agent still exists"
for p in frontend cache; do kubectl -n immutable get pod $p >/dev/null 2>&1 || fail "immutable Pod $p was deleted"; done
exit 0
