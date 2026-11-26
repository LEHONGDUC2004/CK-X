#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
out=$(node-exec cluster3-control-plane '
  m=/etc/kubernetes/manifests/kube-apiserver.yaml
  grep -- "- --enable-admission-plugins=" $m | grep -q ImagePolicyWebhook || { echo "ImagePolicyWebhook not enabled"; exit 1; }
  grep -q -- "- --admission-control-config-file=/etc/kubernetes/epconfig/admission_configuration.yaml" $m || { echo "admission-control-config-file missing"; exit 1; }
  echo ok') && ok "enabled" || fail "$out"
