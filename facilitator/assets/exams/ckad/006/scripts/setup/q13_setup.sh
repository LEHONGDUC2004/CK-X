#!/bin/bash
# Q13: Deployment shared with an emptyDir, running as root.
kubectl delete namespace groups --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace groups >/dev/null
rm -rf /opt/course/13 && mkdir -p /opt/course/13
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: shared, namespace: groups}
spec:
  replicas: 1
  selector:
    matchLabels: {app: shared}
  template:
    metadata:
      labels: {app: shared}
    spec:
      volumes: [{name: data, emptyDir: {}}]
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "touch /data/ok; exec sleep 86400"]
        volumeMounts: [{name: data, mountPath: /data}]
YAML
exit 0
