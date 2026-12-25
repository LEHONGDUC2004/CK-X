#!/bin/bash
# Q15: namespaces payments (registry-policy=enforced) and scratch (unlabeled); no admission policy yet.
wait_api(){ for i in $(seq 1 100); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
kubectl delete validatingadmissionpolicybinding --all >/dev/null 2>&1
kubectl delete validatingadmissionpolicy --all >/dev/null 2>&1
for n in payments scratch; do kubectl delete namespace $n --ignore-not-found --wait=true >/dev/null 2>&1; done
kubectl create namespace payments >/dev/null
kubectl label namespace payments registry-policy=enforced >/dev/null
kubectl create namespace scratch >/dev/null
for n in payments scratch; do for _ in $(seq 1 30); do kubectl -n $n get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done; done
exit 0
