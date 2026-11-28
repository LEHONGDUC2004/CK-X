#!/bin/bash
# Q14: API server with the default NodePort range.
node-exec cluster3-control-plane "sed -i '/--service-node-port-range=/d' /etc/kubernetes/manifests/kube-apiserver.yaml"
for _ in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
kubectl delete namespace ports14 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ports14 >/dev/null
exit 0
