#!/bin/bash
# Q9: missing PriorityClass, nodeSelector for Windows, image tag typo.
kubectl delete namespace reports9 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete priorityclass reports-high --ignore-not-found >/dev/null 2>&1
kubectl create namespace reports9 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: reports, namespace: reports9}
spec:
  replicas: 2
  selector: {matchLabels: {app: reports}}
  template:
    metadata: {labels: {app: reports}}
    spec:
      priorityClassName: reports-high
      nodeSelector: {kubernetes.io/os: windows}
      containers: [{name: web, image: nginx:1.25-alpin}]
YAML
exit 0
