#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get cronjob report -n cron -o jsonpath='{.spec.jobTemplate.spec.activeDeadlineSeconds}/{.spec.jobTemplate.spec.backoffLimit}' 2>/dev/null) || fail "CronJob report not found in namespace cron"
[[ $s == 30/2 ]] || fail "Job activeDeadlineSeconds/backoffLimit = $s (expected: 30/2)"
