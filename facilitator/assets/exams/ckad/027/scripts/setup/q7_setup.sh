#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ns(){ kubectl create namespace "$1" --dry-run=client -o yaml | kubectl apply -f - >/dev/null 2>&1 || true; }
ns drill-cfg
kubectl -n drill-cfg delete pod web --grace-period=0 --force --ignore-not-found >/dev/null 2>&1
kubectl -n drill-cfg delete cm web-cfg --ignore-not-found >/dev/null 2>&1
kubectl -n drill-cfg delete secret web-sec --ignore-not-found >/dev/null 2>&1
exit 0
