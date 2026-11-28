#!/bin/bash
# Q15: two Deployments on ServiceAccount restricted, both with the default token mount.
kubectl delete namespace tokens --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace tokens >/dev/null
kubectl -n tokens create serviceaccount restricted >/dev/null
for d in api worker; do
kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $d, namespace: tokens}
spec:
  replicas: 1
  selector:
    matchLabels: {app: $d}
  template:
    metadata:
      labels: {app: $d}
    spec:
      serviceAccountName: restricted
      containers:
      - name: $d
        image: busybox:1.36
        command: ["sh", "-c", "exec sleep 86400"]
YAML
done
exit 0
