#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get cronjob report -n cron -o jsonpath='{.spec.schedule}|{.spec.concurrencyPolicy}' 2>/dev/null) || fail "CronJob report not found in namespace cron"
[[ $s == '0 4 * * *|Forbid' ]] || fail "schedule|concurrencyPolicy = $s (expected: 0 4 * * *|Forbid)"
