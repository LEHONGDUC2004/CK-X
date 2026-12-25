#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
node-exec cluster2-control-plane "grep -q -- '--encryption-provider-config=' /etc/kubernetes/manifests/kube-apiserver.yaml" || fail "encryption not configured yet"
for s in db-password api-token payment-key; do
  v=$(kubectl -n confidential get secret $s -o jsonpath='{.data.value}' 2>/dev/null | base64 -d)
  echo "$v" | grep -q "^$s-" || fail "cannot read Secret $s through the API"
done
ok "Secrets readable through the API"
