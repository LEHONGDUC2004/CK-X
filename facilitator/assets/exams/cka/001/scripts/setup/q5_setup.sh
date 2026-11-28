#!/bin/bash
# Q5: directory on cluster1-worker and a StorageClass without provisioner.
kubectl delete namespace fast --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete pv fast-pv --ignore-not-found --wait=true >/dev/null 2>&1
node-exec cluster1-worker 'rm -rf /mnt/fast && mkdir -p /mnt/fast'
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: {name: local-storage}
provisioner: kubernetes.io/no-provisioner
volumeBindingMode: WaitForFirstConsumer
YAML
kubectl create namespace fast >/dev/null
exit 0
