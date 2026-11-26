#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
out=$(node-exec cluster3-control-plane '
  D=/etc/kubernetes/epconfig
  grep -qE "defaultAllow: *false" $D/admission_configuration.yaml || { echo "defaultAllow is not false"; exit 1; }
  grep -qE "server: *\"?https://image-bouncer-webhook.local:1323/image_policy\"?" $D/kubeconfig.yaml || { echo "webhook server URL not set"; exit 1; }
  echo ok') && ok "config ok" || fail "$out"
