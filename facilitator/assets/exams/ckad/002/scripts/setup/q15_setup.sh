#!/bin/bash
# Q15: quota + LimitRange reject the Deployment's oversized containers, so no Pod is created.
kubectl delete namespace quota --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace quota >/dev/null
mkdir -p /var/lib/ckx
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ResourceQuota
metadata:
  name: compute-quota
  namespace: quota
spec:
  hard:
    requests.cpu: "1"
    requests.memory: 1Gi
    limits.cpu: "2"
    limits.memory: 2Gi
    pods: "4"
---
apiVersion: v1
kind: LimitRange
metadata:
  name: container-limits
  namespace: quota
spec:
  limits:
  - type: Container
    max:
      cpu: 500m
      memory: 512Mi
    min:
      cpu: 50m
      memory: 64Mi
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: batch
  namespace: quota
spec:
  replicas: 2
  selector:
    matchLabels: {app: batch}
  template:
    metadata:
      labels: {app: batch}
    spec:
      containers:
      - name: worker
        image: busybox:1.36
        command: ["sleep", "1d"]
        resources:
          requests: {cpu: "1", memory: 1Gi}
          limits: {cpu: "1", memory: 1Gi}
YAML
kubectl get resourcequota compute-quota -n quota -o json | jq -cS .spec > /var/lib/ckx/q15-quota.json
kubectl get limitrange container-limits -n quota -o json | jq -cS .spec > /var/lib/ckx/q15-limits.json
exit 0
