#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
f=/home/candidate/argo-helm.yaml
[ -s "$f" ] || fail "missing $f"
grep -q 'name: argocd-server' "$f" || fail "argocd-server not in template"
grep -q 'namespace: argocd' "$f" || fail "template not rendered for namespace argocd"
grep -q 'kind: CustomResourceDefinition' "$f" && fail "template still contains CRDs"
grep -q 'helm.sh/chart: argo-cd-7.7.3' "$f" || fail "not chart version 7.7.3"
ok "template ok"
