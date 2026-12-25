#!/bin/bash
# Q9: reports namespace: tokens are mounted everywhere, a long-lived token Secret exists for reporter.
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
kubectl delete namespace reports --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace reports >/dev/null
for _ in $(seq 1 30); do kubectl -n reports get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done
kubectl -n reports create serviceaccount reporter >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: Secret
metadata:
  name: reporter-token
  namespace: reports
  annotations: {kubernetes.io/service-account.name: reporter}
type: kubernetes.io/service-account-token
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: report-gen, namespace: reports}
spec:
  replicas: 1
  selector: {matchLabels: {app: report-gen}}
  template:
    metadata: {labels: {app: report-gen}}
    spec:
      serviceAccountName: reporter
      containers: [{name: gen, image: busybox:1.37, command: ["sleep", "infinity"]}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: report-ui, namespace: reports}
spec:
  replicas: 1
  selector: {matchLabels: {app: report-ui}}
  template:
    metadata: {labels: {app: report-ui}}
    spec:
      containers: [{name: ui, image: busybox:1.37, command: ["sleep", "infinity"]}]
YAML
kubectl -n reports rollout status deploy/report-gen --timeout=120s >/dev/null 2>&1
kubectl -n reports rollout status deploy/report-ui --timeout=120s >/dev/null 2>&1
exit 0
