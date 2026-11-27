#!/bin/bash
. "$(dirname "$0")/_lib.sh"
h=$(helm history metrics -n monitoring -o json 2>/dev/null) || fail "Release metrics not found in namespace monitoring"
s=$(jq -r 'max_by(.revision) | "\(.revision)|\(.chart)|\(.status)"' <<<"$h")
IFS='|' read -r rev chart st <<<"$s"
[[ $rev -ge 3 && $chart == metrics-0.1.0 && $st == deployed ]] || fail "Release metrics revision|chart|status = $s (expected a rollback to metrics-0.1.0)"
rollout_ok metrics monitoring || fail "Deployment metrics is not ready"
