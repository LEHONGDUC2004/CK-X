#!/bin/bash
. "$(dirname "$0")/_lib.sh"
out=$(node-exec cluster2-control-plane '
  m=/etc/kubernetes/manifests/kube-apiserver.yaml
  for f in "--audit-policy-file=/etc/kubernetes/logpolicy/audit-policy.yaml" "--audit-log-path=/var/log/kubernetes/audit-logs.txt" "--audit-log-maxbackup=2" "--audit-log-maxage=10"; do
    grep -q -- "- $f\$" $m || { echo "missing $f"; exit 1; }
  done
  echo flags-ok') && ok "$out" || fail "$out"
