#!/bin/bash
# Q7: 2 dongles on cluster2-worker, both taken by low-priority Pods.
kubectl delete namespace prio7 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete priorityclass critical batch --ignore-not-found >/dev/null 2>&1
kubectl patch node cluster2-worker --subresource=status --type=json -p '[{"op":"add","path":"/status/capacity/example.com~1dongle","value":"2"}]' >/dev/null
kubectl create namespace prio7 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: batch}
value: 1000
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: low, namespace: prio7}
spec:
  replicas: 2
  selector: {matchLabels: {app: low}}
  template:
    metadata: {labels: {app: low}}
    spec:
      priorityClassName: batch
      containers:
      - name: low
        image: busybox:1.36
        command: ["sh", "-c", "exec sleep 86400"]
        resources: {requests: {example.com/dongle: 1}, limits: {example.com/dongle: 1}}
YAML
kubectl -n prio7 rollout status deploy/low --timeout=120s >/dev/null 2>&1
exit 0
