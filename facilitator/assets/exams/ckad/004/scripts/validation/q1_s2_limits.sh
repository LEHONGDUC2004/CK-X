#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get cronjob cleanup -n ops -o json 2>/dev/null) || fail "CronJob cleanup not found in namespace ops"
jq -e '.spec.successfulJobsHistoryLimit==2 and .spec.failedJobsHistoryLimit==1' <<<"$c" >/dev/null || fail "history limits are $(jq -r '"\(.spec.successfulJobsHistoryLimit)/\(.spec.failedJobsHistoryLimit)"' <<<"$c") (expected 2/1)"
jq -e '.spec.jobTemplate.spec.activeDeadlineSeconds==60' <<<"$c" >/dev/null || fail "jobTemplate activeDeadlineSeconds is $(jq -r '.spec.jobTemplate.spec.activeDeadlineSeconds' <<<"$c") (expected 60)"
