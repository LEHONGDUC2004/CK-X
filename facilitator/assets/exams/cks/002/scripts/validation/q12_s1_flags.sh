#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
out=$(node-exec cluster2-control-plane '
  m=/etc/kubernetes/manifests/kube-apiserver.yaml
  for f in "--audit-policy-file=/etc/kubernetes/logpolicy/audit-policy.yaml" "--audit-log-path=/var/log/kubernetes/audit-logs.txt" "--audit-log-maxbackup=2" "--audit-log-maxage=10"; do
    grep -q -- "- $f\$" $m || { echo "missing $f"; exit 1; }
  done
  echo flags-ok') && ok "$out" || fail "$out"
