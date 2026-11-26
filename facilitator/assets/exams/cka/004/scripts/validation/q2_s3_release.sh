#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
s=$(HOME=/home/candidate helm -n argocd list -o json 2>/dev/null | jq -r '.[] | select(.name=="argocd") | "\(.chart) \(.status)"')
[ "$s" = "argo-cd-7.7.3 deployed" ] && ok "$s" || fail "release: '$s'"
