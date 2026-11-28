#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/9/cronjob.yaml
o=$(kubectl create --dry-run=client -o json -f $f 2>/dev/null) || fail "$f is not a valid manifest"
jq -e '.apiVersion=="batch/v1" and .kind=="CronJob" and .metadata.name=="cleaner" and .spec.schedule=="*/30 * * * *"' <<<"$o" >/dev/null || fail "$f does not describe CronJob cleaner with batch/v1"
kubectl apply --dry-run=server -f $f >/dev/null 2>&1 || fail "$f is rejected by the API server"
