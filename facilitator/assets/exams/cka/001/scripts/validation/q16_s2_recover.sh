#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy recover -n recover >/dev/null 2>&1 || fail "Deployment recover not found in namespace recover"
[[ $(kubectl get deploy recover -n recover -o jsonpath='{.spec.replicas}') == 2 ]] || fail "Deployment recover must keep 2 replicas"
rollout_ok recover recover || fail "Deployment recover does not run 2 ready Pods"
