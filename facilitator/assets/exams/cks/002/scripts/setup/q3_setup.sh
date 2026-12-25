#!/bin/bash
# Q3: ServiceAccount with default automount, Deployment using it
kubectl delete namespace monitoring --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace monitoring >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ServiceAccount
metadata: {name: stats-monitor-sa, namespace: monitoring}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: stats-monitor, namespace: monitoring}
spec:
  replicas: 1
  selector: {matchLabels: {app: stats-monitor}}
  template:
    metadata: {labels: {app: stats-monitor}}
    spec:
      terminationGracePeriodSeconds: 2
      serviceAccountName: stats-monitor-sa
      containers:
      - name: monitor
        image: busybox:1.37
        command: ["sh", "-c", "while true; do sleep 30; done"]
YAML
kubectl -n monitoring rollout status deploy/stats-monitor --timeout=120s >/dev/null 2>&1
exit 0
