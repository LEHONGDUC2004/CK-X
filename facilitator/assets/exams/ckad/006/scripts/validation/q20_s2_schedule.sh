#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get cronjob audit -n audit -o jsonpath='{.spec.schedule}' 2>/dev/null) || fail "CronJob audit not found in namespace audit"
[[ $s =~ ^(\*/5|0/5|0-59/5|0,5,10,15,20,25,30,35,40,45,50,55)\ \*\ \*\ \*\ \*$ ]] || fail "schedule is '$s' (expected every 5 minutes)"
