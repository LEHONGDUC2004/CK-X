#!/bin/bash
kubectl uncordon cluster1-worker2 >/dev/null 2>&1
kubectl delete namespace pdb1 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace pdb1 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: pay, namespace: pdb1}
spec:
  replicas: 3
  selector: {matchLabels: {app: pay}}
  template:
    metadata: {labels: {app: pay}}
    spec:
      topologySpreadConstraints: [{maxSkew: 1, topologyKey: kubernetes.io/hostname, whenUnsatisfiable: ScheduleAnyway, labelSelector: {matchLabels: {app: pay}}}]
      containers: [{name: pay, image: nginx:1.25-alpine}]
YAML
kubectl -n pdb1 rollout status deploy/pay --timeout=120s >/dev/null 2>&1
exit 0
