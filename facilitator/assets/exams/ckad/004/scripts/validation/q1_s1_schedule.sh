#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get cronjob cleanup -n ops -o json 2>/dev/null) || fail "CronJob cleanup not found in namespace ops"
s=$(jq -r '.spec.schedule' <<<"$c")
[[ $s =~ ^30\ 0?1\ \*\ \*\ (1|[Mm][Oo][Nn])$ ]] || fail "schedule is '$s' (expected every Monday at 01:30)"
jq -e '.spec.concurrencyPolicy=="Forbid"' <<<"$c" >/dev/null || fail "concurrencyPolicy is $(jq -r '.spec.concurrencyPolicy' <<<"$c") (expected Forbid)"
jq -e '.spec.startingDeadlineSeconds==120' <<<"$c" >/dev/null || fail "startingDeadlineSeconds is $(jq -r '.spec.startingDeadlineSeconds' <<<"$c") (expected 120)"
jq -e 'any(.spec.jobTemplate.spec.template.spec.containers[]; .name=="cleanup" and .image=="busybox:1.36")' <<<"$c" >/dev/null || fail "no container cleanup with image busybox:1.36"
