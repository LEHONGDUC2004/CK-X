#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
out=$(node-exec cluster2-control-plane '
  m=/etc/kubernetes/manifests/kube-apiserver.yaml
  grep -q -- "- --authorization-mode=Node,RBAC\$" $m || { echo "authorization-mode is not Node,RBAC"; exit 1; }
  grep -- "- --enable-admission-plugins=" $m | grep -q NodeRestriction || { echo "NodeRestriction not enabled"; exit 1; }
  grep -qE -- "- --anonymous-auth=false\$" $m || { echo "--anonymous-auth=false missing"; exit 1; }
  echo ok') && ok "flags ok" || fail "$out"
