#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy api -n api >/dev/null 2>&1 || fail "Deployment api not found in namespace api"
[[ $(kubectl get deploy api -n api -o jsonpath='{.spec.replicas}') == 3 ]] || fail "Deployment api does not have 3 replicas"
rollout_ok api api || fail "Deployment api rollout is not complete"
