#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod urgent -n prio7 -o json 2>/dev/null) || fail "Pod urgent not found in namespace prio7"
jq -e '.spec.priorityClassName=="critical" and .spec.priority==1000000 and .spec.containers[0].resources.requests["example.com/dongle"]=="1"' <<<"$p" >/dev/null || fail "urgent does not use PriorityClass critical with 1 example.com/dongle"
for _ in $(seq 1 20); do pod_ready urgent prio7 && break; sleep 3; done
pod_ready urgent prio7 || fail "Pod urgent does not run"
[[ $(kubectl get deploy low -n prio7 -o jsonpath='{.status.availableReplicas}') == 1 ]] || fail "Deployment low should have lost one Pod to urgent"
