#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get job report-manual -n cron >/dev/null 2>&1 || fail "Job report-manual not found in namespace cron"
kubectl wait --for=condition=Complete job/report-manual -n cron --timeout=60s >/dev/null 2>&1 || fail "Job report-manual did not complete"
j=$(kubectl get job report-manual -n cron -o json)
[[ $(jq -r '.metadata.annotations["cronjob.kubernetes.io/instantiate"] // ""' <<<"$j") == manual ]] || fail "Job report-manual was not created from the CronJob report"
jq '.spec.template.spec.containers' <<<"$j" | report_container || fail "Job report-manual does not run the container of job.yaml"
