#!/bin/bash
# Q4: a bare Pod ledger-api behind Service ledger-api.
kubectl delete namespace fin --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace fin >/dev/null
mkdir -p /opt/course/4
rm -f /opt/course/4/deploy.yaml
cat > /opt/course/4/pod.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: ledger-api
  namespace: fin
  labels:
    app: ledger-api
    tier: backend
spec:
  containers:
  - name: api
    image: nginx:1.25-alpine
    ports:
    - name: http
      containerPort: 80
    env:
    - name: LEDGER_MODE
      value: strict
    - name: LEDGER_REGION
      value: eu-west
YAML
kubectl apply -f /opt/course/4/pod.yaml >/dev/null
kubectl -n fin create service clusterip ledger-api --tcp=80:80 >/dev/null
kubectl -n fin set selector service ledger-api 'app=ledger-api,tier=backend' >/dev/null
exit 0
