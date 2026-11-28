#!/bin/bash
# Q9: importer exits with code 3 because SOURCE_URL is missing; the value is in a ConfigMap.
kubectl delete namespace importer --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace importer >/dev/null
rm -rf /opt/course/9 && mkdir -p /opt/course/9
kubectl -n importer create configmap importer-config --from-literal=SOURCE_URL=s3://bucket/data >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: importer, namespace: importer}
spec:
  replicas: 1
  selector:
    matchLabels: {app: importer}
  template:
    metadata:
      labels: {app: importer}
    spec:
      containers:
      - name: importer
        image: busybox:1.36
        command: ["sh", "-c", "[ -n \"$SOURCE_URL\" ] || { echo 'SOURCE_URL is not set' >&2; exit 3; }; echo \"import ok from $SOURCE_URL\"; exec sleep 86400"]
YAML
exit 0
