#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy batch-runner -n batch1 -o json 2>/dev/null) || fail "Deployment batch-runner not found in namespace batch1"
jq -e 'any(.spec.template.spec.tolerations[]?; .key=="dedicated" and (((.operator // "Equal")=="Equal" and .value=="batch") or .operator=="Exists") and ((.effect // "NoSchedule")=="NoSchedule"))' <<<"$d" >/dev/null || fail "batch-runner does not tolerate dedicated=batch:NoSchedule"
