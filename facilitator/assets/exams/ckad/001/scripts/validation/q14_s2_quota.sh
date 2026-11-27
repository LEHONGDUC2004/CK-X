#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get resourcequota team-quota -n team -o jsonpath='{.spec.hard.pods}|{.spec.hard.requests\.cpu}|{.spec.hard.limits\.memory}' 2>/dev/null) || fail "ResourceQuota team-quota not found in namespace team"
[[ $s == '5|1|1Gi' ]] || fail "ResourceQuota team-quota pods|requests.cpu|limits.memory = $s (expected: 5|1|1Gi)"
