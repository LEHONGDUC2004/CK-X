#!/bin/bash
# Q14: heartbeat app writes to /tmp; it must run hardened.
kubectl delete namespace hardened --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace hardened >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: heartbeat, namespace: hardened}
spec:
  replicas: 1
  selector:
    matchLabels: {app: heartbeat}
  template:
    metadata:
      labels: {app: heartbeat}
    spec:
      containers:
      - name: heartbeat
        image: busybox:1.36
        command: ["sh", "-c", "while true; do date > /tmp/heartbeat || exit 1; sleep 5; done"]
YAML
exit 0
