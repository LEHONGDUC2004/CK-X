#!/bin/bash
# Q4: unhardened Deployment (runs as root, writable root filesystem)
kubectl delete namespace lamp --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace lamp >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: lamp-deployment, namespace: lamp}
spec:
  replicas: 2
  selector: {matchLabels: {app: lamp}}
  template:
    metadata: {labels: {app: lamp}}
    spec:
      terminationGracePeriodSeconds: 2
      containers:
      - name: lamp
        image: busybox:1.37
        command: ["sh", "-c", "while true; do date > /dev/null; sleep 10; done"]
YAML
kubectl -n lamp rollout status deploy/lamp-deployment --timeout=120s >/dev/null 2>&1
exit 0
