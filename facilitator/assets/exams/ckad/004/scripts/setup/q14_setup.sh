#!/bin/bash
# Q14: the quota allows requests.cpu 600m, each Pod asks 700m, so no Pod is created.
kubectl delete namespace heavy --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace heavy >/dev/null
rm -rf /opt/course/14 && mkdir -p /opt/course/14
kubectl -n heavy create quota compute --hard=requests.cpu=600m,requests.memory=600Mi,limits.cpu=1,limits.memory=1Gi >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: heavy, namespace: heavy}
spec:
  replicas: 3
  selector:
    matchLabels: {app: heavy}
  template:
    metadata:
      labels: {app: heavy}
    spec:
      containers:
      - name: heavy
        image: nginx:1.25-alpine
        resources:
          requests: {cpu: 700m, memory: 256Mi}
          limits: {cpu: "1", memory: 512Mi}
YAML
exit 0
