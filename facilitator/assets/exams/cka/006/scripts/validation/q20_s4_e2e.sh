#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy stable20 -n stable20 >/dev/null 2>&1 || fail "the API server does not answer or Deployment stable20 is missing"
[[ $(kubectl get deploy stable20 -n stable20 -o jsonpath='{.spec.replicas}') == 2 ]] || fail "stable20 is not scaled to 2"
rollout_ok stable20 stable20 || fail "stable20 does not run 2 ready Pods"
