#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get cronjob report -n cron -o jsonpath='{.spec.successfulJobsHistoryLimit}/{.spec.failedJobsHistoryLimit}' 2>/dev/null) || fail "CronJob report not found in namespace cron"
[[ $s == 2/1 ]] || fail "successful/failed history limits = $s (expected: 2/1)"
