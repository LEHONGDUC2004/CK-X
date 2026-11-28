#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod custom -n sched9 -o json 2>/dev/null) || fail "Pod custom not found in namespace sched9"
jq -e '.spec.schedulerName=="my-scheduler"' <<<"$p" >/dev/null || fail "Pod custom does not ask for scheduler my-scheduler"
for _ in $(seq 1 20); do pod_ready custom sched9 && break; sleep 3; done
pod_ready custom sched9 || fail "Pod custom does not run"
e=$(kubectl get events -n sched9 -o json | jq -r '[.items[] | select(.involvedObject.name=="custom" and .reason=="Scheduled") | ([.reportingComponent, .reportingController, .source.component] | map(select(. != null and . != "")) | first // "")] | join(" ")')
[[ $e == *my-scheduler* ]] || fail "Pod custom was scheduled by '$e'"
