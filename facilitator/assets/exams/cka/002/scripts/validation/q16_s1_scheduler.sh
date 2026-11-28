#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(node-exec cluster3-control-plane "awk '/image:/{print \$2}' /etc/kubernetes/manifests/kube-scheduler.yaml")
[[ $i == */kube-scheduler:v1.35.8 ]] || fail "kube-scheduler image is '$i'"
for _ in $(seq 1 30); do kubectl -n kube-system get pod kube-scheduler-cluster3-control-plane -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null | grep -q true && exit 0; sleep 3; done
fail "kube-scheduler is not ready"
