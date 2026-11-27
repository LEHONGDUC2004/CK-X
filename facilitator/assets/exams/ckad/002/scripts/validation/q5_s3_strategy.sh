#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy api -n api -o jsonpath='{.spec.strategy.type}|{.spec.strategy.rollingUpdate.maxSurge}|{.spec.strategy.rollingUpdate.maxUnavailable}' 2>/dev/null) || fail "Deployment api not found in namespace api"
[[ $s == 'RollingUpdate|1|0' || $s == 'RollingUpdate|1|0%' ]] || fail "strategy type|maxSurge|maxUnavailable = $s (expected: RollingUpdate|1|0)"
