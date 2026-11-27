#!/bin/bash
# Q10: Deployment report is Pending: its nodeSelector matches no node.
kubectl delete namespace reporting --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace reporting >/dev/null
rm -rf /opt/course/10 && mkdir -p /opt/course/10
kubectl label nodes -l '!node-role.kubernetes.io/control-plane' disktype=ssd --overwrite >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: report, namespace: reporting}
spec:
  replicas: 2
  selector:
    matchLabels: {app: report}
  template:
    metadata:
      labels: {app: report}
    spec:
      nodeSelector:
        disktype: ssd-fast
      containers:
      - name: report
        image: nginx:1.25-alpine
YAML
exit 0
