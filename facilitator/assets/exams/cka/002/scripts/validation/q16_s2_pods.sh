#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy pending-app -n pending16 >/dev/null 2>&1 || fail "Deployment pending-app not found in namespace pending16"
[[ $(kubectl get deploy pending-app -n pending16 -o jsonpath='{.spec.replicas}') == 2 ]] || fail "pending-app must keep 2 replicas"
rollout_ok pending-app pending16 || fail "pending-app does not run 2 ready Pods"
