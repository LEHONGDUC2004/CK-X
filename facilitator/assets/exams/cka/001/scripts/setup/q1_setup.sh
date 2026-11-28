#!/bin/bash
# Q1: workloads spread over both workers, a DaemonSet and a Pod with emptyDir.
kubectl uncordon cluster1-worker2 >/dev/null 2>&1
kubectl taint node cluster1-worker2 dedicated- >/dev/null 2>&1
kubectl delete namespace maint --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace maint >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: DaemonSet
metadata: {name: node-logger, namespace: maint}
spec:
  selector: {matchLabels: {app: node-logger}}
  template:
    metadata: {labels: {app: node-logger}}
    spec:
      containers: [{name: logger, image: busybox:1.36, command: ["sh", "-c", "exec sleep 86400"]}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: shop, namespace: maint}
spec:
  replicas: 4
  selector: {matchLabels: {app: shop}}
  template:
    metadata: {labels: {app: shop}}
    spec:
      topologySpreadConstraints:
      - {maxSkew: 1, topologyKey: kubernetes.io/hostname, whenUnsatisfiable: ScheduleAnyway, labelSelector: {matchLabels: {app: shop}}}
      containers: [{name: web, image: nginx:1.25-alpine}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: buffer, namespace: maint}
spec:
  replicas: 1
  selector: {matchLabels: {app: buffer}}
  template:
    metadata: {labels: {app: buffer}}
    spec:
      affinity:
        nodeAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 100
            preference: {matchExpressions: [{key: kubernetes.io/hostname, operator: In, values: [cluster1-worker2]}]}
      volumes: [{name: scratch, emptyDir: {}}]
      containers: [{name: buffer, image: busybox:1.36, command: ["sh", "-c", "exec sleep 86400"], volumeMounts: [{name: scratch, mountPath: /scratch}]}]
YAML
kubectl -n maint rollout status deploy/shop --timeout=120s >/dev/null 2>&1
kubectl -n maint rollout status deploy/buffer --timeout=120s >/dev/null 2>&1
exit 0
