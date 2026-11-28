#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy waiting16 -n waiting16 >/dev/null 2>&1 || fail "Deployment waiting16 not found"
[[ $(kubectl get deploy waiting16 -n waiting16 -o jsonpath='{.spec.replicas}') == 2 ]] || fail "waiting16 must keep 2 replicas"
rollout_ok waiting16 waiting16 || fail "waiting16 does not run 2 ready Pods"
