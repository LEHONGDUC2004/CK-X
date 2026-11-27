#!/bin/bash
# Q13: Deployment vault-agent runs as root with default privileges.
kubectl delete namespace vault --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace vault >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: vault-agent
  namespace: vault
spec:
  replicas: 1
  selector:
    matchLabels: {app: vault-agent}
  template:
    metadata:
      labels: {app: vault-agent}
    spec:
      containers:
      - name: agent
        image: busybox:1.36
        command: ["sleep", "1d"]
YAML
exit 0
