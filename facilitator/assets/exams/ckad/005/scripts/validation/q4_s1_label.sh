#!/bin/bash
. "$(dirname "$0")/_lib.sh"
. "$(dirname "$0")/q4_lib.sh"
[[ -n $worker ]] || fail "no worker node found"
l=$(kubectl get nodes -l disk=ssd -o jsonpath='{.items[*].metadata.name}')
[[ $l == "$worker" ]] || fail "nodes with disk=ssd: '$l' (expected only the worker $worker)"
