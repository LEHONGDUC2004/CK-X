#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy worker -n jobs-api >/dev/null 2>&1 || fail "Deployment worker not found in namespace jobs-api"
rollout_ok worker jobs-api || fail "Deployment worker is not running"
p=$(live_pods worker jobs-api | head -1)
kubectl logs "$p" -n jobs-api 2>/dev/null | grep -q 'worker started in queue mode' || fail "worker does not run in queue mode"
