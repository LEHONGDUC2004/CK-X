#!/bin/bash
# Q5: four revisions: 1 ok, 2 ok, 3 image typo, 4 crashing command.
kubectl delete namespace billing --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace billing >/dev/null
rm -rf /opt/course/5 && mkdir -p /opt/course/5
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: billing
  namespace: billing
  annotations: {kubernetes.io/change-cause: "v1: initial release"}
spec:
  replicas: 2
  selector:
    matchLabels: {app: billing}
  template:
    metadata:
      labels: {app: billing}
    spec:
      containers:
      - name: nginx
        image: nginx:1.25-alpine
YAML
kubectl -n billing rollout status deploy/billing --timeout=120s >/dev/null 2>&1
rev() { kubectl -n billing patch deploy billing --type=json -p "$1" >/dev/null; }
rev '[{"op":"add","path":"/metadata/annotations/kubernetes.io~1change-cause","value":"v2: nginx 1.26"},{"op":"replace","path":"/spec/template/spec/containers/0/image","value":"nginx:1.26-alpine"}]'
kubectl -n billing rollout status deploy/billing --timeout=120s >/dev/null 2>&1
rev '[{"op":"add","path":"/metadata/annotations/kubernetes.io~1change-cause","value":"v3: nginx 1.26 hotfix"},{"op":"replace","path":"/spec/template/spec/containers/0/image","value":"nginx:1.26-alpne"}]'
sleep 3
rev '[{"op":"add","path":"/metadata/annotations/kubernetes.io~1change-cause","value":"v4: new entrypoint"},{"op":"replace","path":"/spec/template/spec/containers/0/image","value":"nginx:1.26-alpine"},{"op":"add","path":"/spec/template/spec/containers/0/command","value":["sh","-c","echo starting; exit 1"]}]'
exit 0
