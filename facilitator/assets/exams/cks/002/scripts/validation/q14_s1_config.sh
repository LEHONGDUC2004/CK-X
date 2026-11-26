#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
out=$(node-exec cluster2-control-plane '
  m=/etc/kubernetes/manifests/kube-apiserver.yaml; f=/etc/kubernetes/enc/encryption.yaml
  grep -q -- "- --encryption-provider-config=$f\$" $m || { echo "flag --encryption-provider-config missing"; exit 1; }
  grep -q "kind: EncryptionConfiguration" $f && grep -q "aescbc" $f && grep -q "name: key1" $f || { echo "encryption.yaml incomplete"; exit 1; }
  echo ok') && ok "configured" || fail "$out"
