#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get cronjob rotate -n rotate -o json 2>/dev/null) || fail "CronJob rotate not found in namespace rotate"
jq -e '.spec.jobTemplate.spec | .completions==4 and .parallelism==2 and .backoffLimit==2' <<<"$c" >/dev/null || fail "jobTemplate is $(jq -c '.spec.jobTemplate.spec | {completions,parallelism,backoffLimit}' <<<"$c")"
jq -e 'any(.spec.jobTemplate.spec.template.spec.containers[]; .name=="rotate" and .image=="busybox:1.36")' <<<"$c" >/dev/null || fail "no container rotate with image busybox:1.36"
