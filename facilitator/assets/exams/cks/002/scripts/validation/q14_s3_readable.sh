#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
node-exec cluster2-control-plane "grep -q -- '--encryption-provider-config=' /etc/kubernetes/manifests/kube-apiserver.yaml" || fail "encryption not configured yet"
v=$(kubectl -n confidential get secret db-password -o jsonpath='{.data.value}' 2>/dev/null | base64 -d)
echo "$v" | grep -q '^db-password-' && ok "readable" || fail "cannot read secret db-password"
