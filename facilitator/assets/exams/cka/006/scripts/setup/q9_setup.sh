#!/bin/bash
# Q9: no control-plane toleration, a nodeSelector no node has, a host port already used by node-exporter.
kubectl delete namespace logging9 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace logging9 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: DaemonSet
metadata: {name: node-exporter, namespace: logging9}
spec:
  selector: {matchLabels: {app: node-exporter}}
  template:
    metadata: {labels: {app: node-exporter}}
    spec:
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: exporter, image: busybox:1.36, command: ["sh", "-c", "exec nc -lk -p 9100 -e echo metrics"], ports: [{containerPort: 9100, hostPort: 9100}]}]
---
apiVersion: apps/v1
kind: DaemonSet
metadata: {name: log-agent, namespace: logging9}
spec:
  selector: {matchLabels: {app: log-agent}}
  template:
    metadata: {labels: {app: log-agent}}
    spec:
      nodeSelector: {kubernetes.io/os: linuxx}
      containers: [{name: agent, image: busybox:1.36, command: ["sh", "-c", "exec sleep 86400"], ports: [{containerPort: 9100, hostPort: 9100}]}]
YAML
kubectl -n logging9 rollout status ds/node-exporter --timeout=120s >/dev/null 2>&1
exit 0
