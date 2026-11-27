#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get cronjob report -n cron -o jsonpath='{.spec.schedule}|{.spec.concurrencyPolicy}' 2>/dev/null) || fail "CronJob report not found in namespace cron"
[[ $s == '*/30 * * * *|Forbid' ]] || fail "schedule|concurrencyPolicy = $s (expected: */30 * * * *|Forbid)"
