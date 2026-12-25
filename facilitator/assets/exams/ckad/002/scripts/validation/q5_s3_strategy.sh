#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy api -n api -o jsonpath='{.spec.strategy.type}|{.spec.strategy.rollingUpdate.maxSurge}|{.spec.strategy.rollingUpdate.maxUnavailable}' 2>/dev/null) || fail "Deployment api not found in namespace api"
IFS='|' read -r type surge unavail <<<"$s"
# With 3 replicas maxSurge rounds up and maxUnavailable down: up to 33% means 1 and 0.
small() { [[ $1 =~ ^([0-9]+)%$ ]] && (( 10#${BASH_REMATCH[1]} <= 33 )); }
[[ $type == RollingUpdate ]] && { [[ $surge == 1 ]] || { [[ $surge != 0% ]] && small "$surge"; }; } && { [[ $unavail == 0 ]] || small "$unavail"; } || fail "strategy type|maxSurge|maxUnavailable = $s (expected: RollingUpdate|1|0)"
