#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get priorityclass critical -o json 2>/dev/null) || fail "PriorityClass critical not found"
jq -e '.value==1000000 and (.globalDefault // false)==false and ((.preemptionPolicy // "PreemptLowerPriority")=="PreemptLowerPriority")' <<<"$c" >/dev/null || fail "critical is $(jq -c '{value,globalDefault,preemptionPolicy}' <<<"$c")"
