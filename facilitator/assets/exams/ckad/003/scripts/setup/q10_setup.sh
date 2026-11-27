#!/bin/bash
# Q10: worker crashes because of a typo in its MODE variable.
kubectl delete namespace jobs-api --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace jobs-api >/dev/null
rm -rf /opt/course/10 && mkdir -p /opt/course/10
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: worker, namespace: jobs-api}
spec:
  replicas: 1
  selector:
    matchLabels: {app: worker}
  template:
    metadata:
      labels: {app: worker}
    spec:
      containers:
      - name: worker
        image: busybox:1.36
        env: [{name: MODE, value: qeue}]
        command: ["sh", "-c", "case \"$MODE\" in queue|batch) echo \"worker started in $MODE mode\"; sleep 1d;; *) echo \"FATAL: unknown MODE '$MODE'\"; exit 2;; esac"]
YAML
exit 0
