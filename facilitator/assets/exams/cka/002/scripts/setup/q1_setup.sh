#!/bin/bash
# Q1: four revisions with change causes; the v1.1 one is revision 2.
kubectl delete namespace release --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace release >/dev/null
rm -rf /opt/course/1 && mkdir -p /opt/course/1
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: portal
  namespace: release
  annotations: {kubernetes.io/change-cause: "v1.0 stable"}
spec:
  replicas: 2
  selector: {matchLabels: {app: portal}}
  template:
    metadata: {labels: {app: portal}}
    spec:
      containers: [{name: web, image: nginx:1.25-alpine}]
YAML
kubectl -n release rollout status deploy/portal --timeout=120s >/dev/null 2>&1
rev() { kubectl -n release patch deploy portal --type=json -p "$1" >/dev/null; kubectl -n release rollout status deploy/portal --timeout=120s >/dev/null 2>&1; }
rev '[{"op":"add","path":"/metadata/annotations/kubernetes.io~1change-cause","value":"v1.1 new ui"},{"op":"replace","path":"/spec/template/spec/containers/0/image","value":"nginx:1.26-alpine"}]'
rev '[{"op":"add","path":"/metadata/annotations/kubernetes.io~1change-cause","value":"v1.2 feature x"},{"op":"add","path":"/spec/template/spec/containers/0/env","value":[{"name":"FEATURE_X","value":"on"}]}]'
rev '[{"op":"add","path":"/metadata/annotations/kubernetes.io~1change-cause","value":"v1.3 experimental"},{"op":"replace","path":"/spec/template/spec/containers/0/image","value":"nginx:1.27-alpine"}]'
exit 0
