#!/bin/bash
. "$(dirname "$0")/_lib.sh"
t=$(kubectl get node cluster1-worker2 -o json | jq -c '[.spec.taints[]? | select(.key=="dedicated")]')
[[ $t == '[{"effect":"NoSchedule","key":"dedicated","value":"batch"}]' ]] || fail "cluster1-worker2 has dedicated taints $t"
