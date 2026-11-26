#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
j=$(kubectl -n drill-batch get cronjob report -o json 2>/dev/null) || { echo "ERR: CronJob report not found"; exit 1; }
r=$(echo "$j" | jq -r "[.spec.schedule, .spec.concurrencyPolicy, .spec.successfulJobsHistoryLimit, .spec.failedJobsHistoryLimit, .spec.jobTemplate.spec.template.spec.restartPolicy] | map(tostring) | join(\"|\")")
[ "$r" = "*/15 * * * *|Forbid|2|1|Never" ] || { echo "ERR: schedule|concurrency|successLimit|failLimit|restartPolicy = $r"; exit 1; }
echo "OK"; exit 0
