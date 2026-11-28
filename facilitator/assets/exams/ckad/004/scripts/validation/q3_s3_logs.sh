#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get pod reader -n shared >/dev/null 2>&1 || fail "Pod reader not found in namespace shared"
pod_ready writer shared || fail "Pod writer is not Ready"
pod_ready reader shared || fail "Pod reader is not Ready"
a=$(kubectl logs reader -n shared --tail=-1 2>/dev/null | grep -c '[0-9]:[0-9][0-9]:[0-9][0-9]')
sleep 12
b=$(kubectl logs reader -n shared --tail=-1 2>/dev/null | grep -c '[0-9]:[0-9][0-9]:[0-9][0-9]')
[[ $b -gt $a && $b -ge 2 ]] || fail "reader logs do not grow with date lines (before=$a after=$b)"
