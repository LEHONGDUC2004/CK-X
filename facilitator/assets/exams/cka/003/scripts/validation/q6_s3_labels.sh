#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for o in deploy/stats svc/stats configmap/stats-config; do
    [[ $(kubectl get $o -n stats6 -o jsonpath='{.metadata.labels.env}' 2>/dev/null) == prod ]] || fail "$o in stats6 has no label env=prod"
done
