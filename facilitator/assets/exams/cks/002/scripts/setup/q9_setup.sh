#!/bin/bash
# Q9: Deployment with three alpine versions, no SBOM file
mkdir -p /opt/course/9
rm -f /opt/course/9/alpine.spdx
chown -R candidate: /opt/course/9 2>/dev/null || true
kubectl delete namespace alpine --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace alpine >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: alpine, namespace: alpine}
spec:
  replicas: 1
  selector: {matchLabels: {app: alpine}}
  template:
    metadata: {labels: {app: alpine}}
    spec:
      terminationGracePeriodSeconds: 2
      containers:
      - {name: alpine-a, image: "alpine:3.19", command: ["sleep", "infinity"]}
      - {name: alpine-b, image: "alpine:3.20", command: ["sleep", "infinity"]}
      - {name: alpine-c, image: "alpine:3.22", command: ["sleep", "infinity"]}
YAML
exit 0
