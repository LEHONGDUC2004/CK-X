#!/bin/bash
# Q16: namespace audit with two Pods; no user auditor yet. The CSR signer needs a healthy controller-manager.
wait_api(){ for i in $(seq 1 100); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
for _ in $(seq 1 60); do
  [[ $(kubectl -n kube-system get pod kube-controller-manager-cluster3-control-plane -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null) == True ]] && break
  sleep 5
done
kubectl delete csr auditor --ignore-not-found >/dev/null 2>&1
kubectl delete namespace audit --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace audit >/dev/null
for _ in $(seq 1 30); do kubectl -n audit get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done
kubectl -n audit run web1 --image=busybox:1.37 --command -- sleep infinity >/dev/null
kubectl -n audit run web2 --image=busybox:1.37 --command -- sleep infinity >/dev/null
kubectl -n audit create secret generic db-pass --from-literal=password=x >/dev/null
rm -rf /opt/course/16; mkdir -p /opt/course/16
exit 0
