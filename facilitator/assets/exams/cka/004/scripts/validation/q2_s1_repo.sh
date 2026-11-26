#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
u=$(HOME=/home/candidate helm repo list -o json 2>/dev/null | jq -r '.[] | select(.name=="argo") | .url')
echo "$u" | grep -qE '^https://argoproj.github.io/argo-helm/?$' && ok "repo $u" || fail "repo argo url='$u'"
