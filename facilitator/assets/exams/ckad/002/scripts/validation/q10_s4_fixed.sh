#!/bin/bash
. "$(dirname "$0")/_lib.sh"
cmd=$(kubectl get pod oven -n kitchen -o json 2>/dev/null | jq -c '.spec.containers[0].command') || fail "Pod oven not found in namespace kitchen"
[[ $cmd == *'test -f /etc/oven/temperature'* && $cmd == *'sleep 1d'* ]] || fail "The command of Pod oven was changed"
pod_ready oven kitchen || fail "Pod oven is not Ready"
v=$(kubectl exec oven -n kitchen -- cat /etc/oven/temperature 2>/dev/null)
[[ $v == 180 ]] || fail "/etc/oven/temperature in Pod oven contains '$v' (expected: 180)"
