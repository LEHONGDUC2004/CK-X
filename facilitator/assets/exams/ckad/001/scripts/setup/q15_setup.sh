#!/bin/bash
# Q15: uploader runs as root; it must run as uid 2000 / gid 3000 with group-owned storage.
kubectl delete namespace uploads --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace uploads >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: uploader, namespace: uploads}
spec:
  replicas: 1
  selector:
    matchLabels: {app: uploader}
  template:
    metadata:
      labels: {app: uploader}
    spec:
      containers:
      - name: uploader
        image: busybox:1.36
        command: ["sh", "-c", "echo uploaded > /data/upload.txt; sleep 1d"]
        volumeMounts: [{name: data, mountPath: /data}]
      volumes:
      - name: data
        emptyDir: {}
YAML
exit 0
