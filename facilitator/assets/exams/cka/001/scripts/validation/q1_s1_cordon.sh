#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get node cluster1-worker2 -o jsonpath='{.spec.unschedulable}' 2>/dev/null) == true ]] || fail "cluster1-worker2 is still schedulable"
