#!/bin/bash
# Q11: manifests that use API versions removed from Kubernetes.
kubectl delete namespace ledger --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ledger >/dev/null
rm -rf /opt/course/11 && mkdir -p /opt/course/11
cat > /opt/course/11/deploy.yaml <<'YAML'
apiVersion: apps/v1beta1
kind: Deployment
metadata:
  name: ledger
  namespace: ledger
spec:
  replicas: 1
  template:
    metadata:
      labels:
        app: ledger
    spec:
      containers:
      - name: ledger
        image: nginx:1.25-alpine
        resources:
          requests:
            cpu: 50m
YAML
cat > /opt/course/11/hpa.yaml <<'YAML'
apiVersion: autoscaling/v2beta2
kind: HorizontalPodAutoscaler
metadata:
  name: ledger
  namespace: ledger
spec:
  scaleTargetRef:
    apiVersion: apps/v1beta1
    kind: Deployment
    name: ledger
  minReplicas: 1
  maxReplicas: 3
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
YAML
exit 0
