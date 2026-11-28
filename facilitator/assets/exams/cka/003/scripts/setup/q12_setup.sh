#!/bin/bash
# Q12: nodeSelector with a typo and a CPU request no node can give.
kubectl label nodes --all tier- >/dev/null 2>&1
kubectl label node cluster2-worker tier=analytics >/dev/null
kubectl delete namespace analytics12 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace analytics12 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: analytics, namespace: analytics12}
spec:
  replicas: 1
  selector: {matchLabels: {app: analytics}}
  template:
    metadata: {labels: {app: analytics}}
    spec:
      nodeSelector: {tier: analytic}
      containers:
      - name: analytics
        image: busybox:1.36
        command: ["sh", "-c", "exec sleep 86400"]
        resources: {requests: {cpu: "64"}}
YAML
exit 0
