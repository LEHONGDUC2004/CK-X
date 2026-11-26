#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
for c in application appproject applicationset; do
  retry kubectl apply --server-side -f https://raw.githubusercontent.com/argoproj/argo-cd/v2.13.0/manifests/crds/$c-crd.yaml
done
helm repo remove argo >/dev/null 2>&1 || true
rm -f /home/candidate/argo-helm.yaml
exit 0
