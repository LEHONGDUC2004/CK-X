#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
v=$(HOME=/home/candidate helm -n argocd get values argocd -a -o json 2>/dev/null | jq -r '.crds.install')
[ "$v" = "false" ] || fail "crds.install=$v"
o=$(kubectl get crd applications.argoproj.io -o jsonpath='{.metadata.annotations.meta\.helm\.sh/release-name}' 2>/dev/null)
[ -z "$o" ] && ok "CRDs not managed by the release" || fail "CRDs owned by release $o"
