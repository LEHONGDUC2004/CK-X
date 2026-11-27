#!/bin/bash
# Q3: app writes a log file inside its container; candidate adds a log sidecar.
kubectl delete namespace logging --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace logging >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: logger
  namespace: logging
spec:
  replicas: 1
  selector:
    matchLabels: {app: logger}
  template:
    metadata:
      labels: {app: logger}
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /var/log/app; while true; do echo \"$(date) order processed\" >> /var/log/app/app.log; sleep 2; done"]
YAML
exit 0
