#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'c=$(grep -o -- "--config=[^ ]*" /etc/kubernetes/manifests/kube-scheduler.yaml | cut -d= -f2); [ -z "$c" ] || [ -f "$c" ] && echo ok || echo "missing $c"')
[[ $r == ok ]] || fail "kube-scheduler --config points at a file that does not exist ($r)"
for _ in $(seq 1 30); do kubectl -n kube-system get pod kube-scheduler-cluster3-control-plane -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null | grep -q true && exit 0; sleep 3; done
fail "kube-scheduler is not ready"
