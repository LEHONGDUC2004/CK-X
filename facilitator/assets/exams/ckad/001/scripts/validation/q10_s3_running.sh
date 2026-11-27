#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy report -n reporting >/dev/null 2>&1 || fail "Deployment report not found in namespace reporting"
rollout_ok report reporting || fail "Deployment report does not run 2 ready replicas"
