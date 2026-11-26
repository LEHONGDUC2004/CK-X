#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
c=$(kubectl -n drill-batch get cronjob report -o json 2>/dev/null | jq -r ".spec.jobTemplate.spec.template.spec.containers[0] | [.image, ((.command // []) + (.args // []) | join(\" \"))] | join(\"|\")")
case "$c" in busybox*"|"*"echo report-\$(date +%F)"*) ;; *) echo "ERR: image|command = $c"; exit 1;; esac
kubectl -n drill-batch create job report-check --from=cronjob/report >/dev/null 2>&1
kubectl -n drill-batch wait --for=condition=complete job/report-check --timeout=60s >/dev/null 2>&1
o=$(kubectl -n drill-batch logs job/report-check 2>/dev/null); kubectl -n drill-batch delete job report-check --ignore-not-found >/dev/null 2>&1
echo "$o" | grep -Eq "^report-[0-9]{4}-[0-9]{2}-[0-9]{2}$" || { echo "ERR: job output \"$o\" is not report-YYYY-MM-DD (is the date expanded by a shell?)"; exit 1; }
echo "OK"; exit 0
