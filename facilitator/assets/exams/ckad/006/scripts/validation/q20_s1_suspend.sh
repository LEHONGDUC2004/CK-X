#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get cronjob audit -n audit -o json 2>/dev/null) || fail "CronJob audit not found in namespace audit"
jq -e '(.spec.suspend // false)==false' <<<"$c" >/dev/null || fail "CronJob audit is suspended"
