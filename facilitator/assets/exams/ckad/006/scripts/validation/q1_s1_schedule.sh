#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get cronjob rotate -n rotate -o json 2>/dev/null) || fail "CronJob rotate not found in namespace rotate"
jq -e '.spec.schedule=="15 2 * * *"' <<<"$c" >/dev/null || fail "schedule is '$(jq -r .spec.schedule <<<"$c")' (expected every day at 02:15)"
jq -e '.spec.timeZone=="Asia/Ho_Chi_Minh"' <<<"$c" >/dev/null || fail "timeZone is '$(jq -r '.spec.timeZone // "unset"' <<<"$c")' (expected Asia/Ho_Chi_Minh)"
jq -e '.spec.concurrencyPolicy=="Replace"' <<<"$c" >/dev/null || fail "concurrencyPolicy is $(jq -r .spec.concurrencyPolicy <<<"$c") (expected Replace)"
