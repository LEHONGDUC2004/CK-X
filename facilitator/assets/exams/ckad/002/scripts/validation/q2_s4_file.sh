#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/2/cronjob.yaml
[[ -s $f ]] || fail "$f not found"
s=$(kubectl create --dry-run=client -f "$f" -o jsonpath='{.kind}/{.metadata.name}' 2>&1)
[[ $s == CronJob/report ]] || fail "$f is not the CronJob report: $s"
kubectl create --dry-run=client -f "$f" -o json 2>/dev/null | jq '.spec.jobTemplate.spec.template.spec.containers' | report_container || fail "$f does not keep the container of job.yaml"
