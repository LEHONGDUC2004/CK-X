#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get job report-manual -n cron >/dev/null 2>&1 || fail "Job report-manual not found in namespace cron"
kubectl wait --for=condition=Complete job/report-manual -n cron --timeout=60s >/dev/null 2>&1 || fail "Job report-manual did not complete"
img=$(kubectl get job report-manual -n cron -o jsonpath='{.spec.template.spec.containers[0].image}')
[[ $img == busybox:1.36 ]] || fail "Job report-manual uses image $img, not the CronJob's busybox:1.36"
