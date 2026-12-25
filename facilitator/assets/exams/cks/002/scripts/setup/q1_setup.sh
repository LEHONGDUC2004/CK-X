#!/bin/bash
# Q1: prod/public namespaces with web + client Pods, no NetworkPolicy
kubectl delete namespace prod public --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace prod >/dev/null && kubectl label namespace prod env=prod >/dev/null
kubectl create namespace public >/dev/null && kubectl label namespace public env=public >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: web, namespace: prod}
spec:
  replicas: 1
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      terminationGracePeriodSeconds: 2
      containers: [{name: nginx, image: "nginx:1.27-alpine", ports: [{containerPort: 80}]}]
---
apiVersion: v1
kind: Service
metadata: {name: web, namespace: prod}
spec:
  selector: {app: web}
  ports: [{port: 80}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: client, namespace: prod}
spec:
  replicas: 1
  selector: {matchLabels: {app: client}}
  template:
    metadata: {labels: {app: client}}
    spec:
      terminationGracePeriodSeconds: 2
      containers: [{name: c, image: "busybox:1.37", command: ["sleep", "infinity"]}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: public-web, namespace: public}
spec:
  replicas: 1
  selector: {matchLabels: {app: public-web}}
  template:
    metadata: {labels: {app: public-web}}
    spec:
      terminationGracePeriodSeconds: 2
      containers: [{name: nginx, image: "nginx:1.27-alpine", ports: [{containerPort: 80}]}]
---
apiVersion: v1
kind: Service
metadata: {name: public-web, namespace: public}
spec:
  selector: {app: public-web}
  ports: [{port: 80}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: client, namespace: public}
spec:
  replicas: 1
  selector: {matchLabels: {app: client}}
  template:
    metadata: {labels: {app: client}}
    spec:
      terminationGracePeriodSeconds: 2
      containers: [{name: c, image: "busybox:1.37", command: ["sleep", "infinity"]}]
YAML
for d in prod/web prod/client public/public-web public/client; do
  kubectl -n "${d%/*}" rollout status deploy/"${d#*/}" --timeout=120s >/dev/null 2>&1
done
exit 0
