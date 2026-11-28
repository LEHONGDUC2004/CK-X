#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get node cluster1-worker2 -o jsonpath='{.spec.unschedulable}' 2>/dev/null) == true ]] || fail "cluster1-worker2 is still schedulable"
for d in shop buffer; do rollout_ok $d maint || fail "Deployment $d in maint is not fully available"; done
on=$(kubectl get pods -n maint -l 'app in (shop,buffer)' --field-selector spec.nodeName=cluster1-worker2 -o name | tr '\n' ' ')
[[ -z $on ]] || fail "still on cluster1-worker2: $on"
