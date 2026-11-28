#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy reports -n reports9 >/dev/null 2>&1 || fail "Deployment reports not found in namespace reports9"
[[ $(kubectl get deploy reports -n reports9 -o jsonpath='{.spec.replicas}') == 2 ]] || fail "reports must keep 2 replicas"
rollout_ok reports reports9 || fail "reports does not run 2 ready Pods"
