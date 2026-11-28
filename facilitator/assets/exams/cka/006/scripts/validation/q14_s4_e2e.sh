#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 20); do kubectl -n kube-system get pod kube-controller-manager-cluster2-control-plane -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null | grep -q true && break; sleep 3; done
rollout_ok rebuild14 rebuild14 || fail "rebuild14 does not run 2 ready Pods"
for _ in $(seq 1 10); do kubectl -n fresh14 get serviceaccount default >/dev/null 2>&1 && exit 0; sleep 3; done
fail "namespace fresh14 has no ServiceAccount default"
