#!/bin/bash
. "$(dirname "$0")/_lib.sh"
l=$(kubectl get nodes -l disktype=ssd -o jsonpath='{.items[*].metadata.name}')
[[ $l == cluster1-worker ]] || fail "nodes with disktype=ssd: '$l' (expected only cluster1-worker)"
