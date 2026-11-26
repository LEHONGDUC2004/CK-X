#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ns(){ kubectl create namespace "$1" --dry-run=client -o yaml | kubectl apply -f - >/dev/null 2>&1 || true; }
ns drill-crd
kubectl delete crd widgets.drill.example.com --ignore-not-found >/dev/null 2>&1
exit 0
