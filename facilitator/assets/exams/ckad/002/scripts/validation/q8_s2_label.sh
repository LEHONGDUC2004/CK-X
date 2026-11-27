#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for r in deploy/inventory svc/inventory; do
    v=$(kubectl get $r -n inv-prod -o jsonpath='{.metadata.labels.env}' 2>/dev/null) || fail "$r not found in namespace inv-prod"
    [[ $v == prod ]] || fail "$r has no label env=prod"
done
