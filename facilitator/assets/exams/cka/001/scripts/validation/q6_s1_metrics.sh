#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get deploy -A -l k8s-app=metrics-server -o name 2>/dev/null | wc -l) -le 1 ]] || fail "more than one metrics-server Deployment exists"
rollout_ok metrics-server kube-system || fail "Deployment metrics-server in kube-system is not available"
for _ in $(seq 1 20); do kubectl top nodes --no-headers 2>/dev/null | grep -q cluster1-worker && exit 0; sleep 5; done
fail "kubectl top nodes does not return metrics"
