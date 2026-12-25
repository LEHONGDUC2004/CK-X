#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(kubectl -n monitoring get sa stats-monitor-sa -o jsonpath='{.automountServiceAccountToken}' 2>/dev/null)
[ "$v" = "false" ] && ok "automount disabled" || fail "automountServiceAccountToken=${v:-unset}"
