#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
out=$(node-exec cluster2-control-plane '
  m=/etc/kubernetes/manifests/kube-apiserver.yaml
  grep -q -- "- --authorization-mode=Node,RBAC\$" $m || { echo "authorization-mode not Node,RBAC"; exit 1; }
  grep -- "- --enable-admission-plugins=" $m | grep -q NodeRestriction || { echo "NodeRestriction not enabled"; exit 1; }
  echo ok') && ok "flags ok" || fail "$out"
