#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get cronjob cleaner -n legacy9 -o json 2>/dev/null) || fail "CronJob cleaner not found in namespace legacy9"
jq -e '.spec.schedule=="*/30 * * * *" and .spec.jobTemplate.spec.template.spec.containers[0].image=="busybox:1.36"' <<<"$c" >/dev/null || fail "CronJob cleaner does not match the manifest"
