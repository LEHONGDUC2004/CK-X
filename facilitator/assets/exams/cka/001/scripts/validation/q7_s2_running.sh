#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy agent -n monitoring >/dev/null 2>&1 || fail "Deployment agent not found in namespace monitoring"
[[ $(kubectl get deploy agent -n monitoring -o jsonpath='{.spec.replicas}') == 2 ]] || fail "Deployment agent does not run 2 replicas"
rollout_ok agent monitoring || fail "Deployment agent is not fully rolled out"
