#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy canary20 -n canary20 >/dev/null 2>&1 || fail "the API server does not answer or Deployment canary20 is missing"
[[ $(kubectl get deploy canary20 -n canary20 -o jsonpath='{.spec.replicas}') == 2 ]] || fail "canary20 is not scaled to 2"
rollout_ok canary20 canary20 || fail "canary20 does not run 2 ready Pods"
