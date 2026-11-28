#!/bin/bash
# Q8: quota of 3 Pods with maxSurge 1, an image tag typo, readiness on the wrong port.
kubectl delete namespace roll8 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace roll8 >/dev/null
kubectl -n roll8 create quota pods --hard=pods=3 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: web, namespace: roll8}
spec:
  replicas: 3
  strategy: {type: RollingUpdate, rollingUpdate: {maxSurge: 1, maxUnavailable: 0}}
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      containers:
      - name: web
        image: nginx:1.26-alpine
        readinessProbe: {tcpSocket: {port: 80}, periodSeconds: 3}
YAML
kubectl -n roll8 rollout status deploy/web --timeout=120s >/dev/null 2>&1
kubectl -n roll8 patch deploy web --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/image","value":"nginx:1.27-alpinee"},{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/tcpSocket/port","value":8080}]' >/dev/null
exit 0
