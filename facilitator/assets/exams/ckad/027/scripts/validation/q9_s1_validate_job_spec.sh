#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
j=$(kubectl -n drill-batch get job count-job -o json 2>/dev/null) || { echo "ERR: Job count-job not found"; exit 1; }
r=$(echo "$j" | jq -r "[.spec.completions, .spec.parallelism, .spec.backoffLimit, .spec.activeDeadlineSeconds, .spec.template.spec.restartPolicy, .spec.template.spec.containers[0].image] | map(tostring) | join(\" \")")
case "$r" in "3 2 2 120 Never busybox"*) ;; *) echo "ERR: completions parallelism backoffLimit deadline restartPolicy image = $r"; exit 1;; esac
echo "OK"; exit 0
