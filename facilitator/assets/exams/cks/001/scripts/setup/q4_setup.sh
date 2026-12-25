#!/bin/bash
# Q4: billing reads the DB password from an env variable.
kubectl delete namespace billing --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace billing >/dev/null
for _ in $(seq 1 30); do kubectl -n billing get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done
kubectl -n billing create secret generic billing-db --from-literal=password='Old-Pass-2024' --from-literal=user=billing >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: billing, namespace: billing}
spec:
  replicas: 2
  selector: {matchLabels: {app: billing}}
  template:
    metadata: {labels: {app: billing}}
    spec:
      containers:
      - name: billing
        image: busybox:1.37
        command: ["sleep", "infinity"]
        env:
        - name: DB_PASSWORD
          valueFrom: {secretKeyRef: {name: billing-db, key: password}}
YAML
kubectl -n billing rollout status deploy/billing --timeout=120s >/dev/null 2>&1
exit 0
