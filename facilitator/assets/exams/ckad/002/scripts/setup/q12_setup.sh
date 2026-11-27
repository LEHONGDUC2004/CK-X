#!/bin/bash
# Q12: Deployment billing needs config from a file and credentials from a Secret.
kubectl delete namespace billing --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace billing >/dev/null
rm -rf /opt/course/12 && mkdir -p /opt/course/12
printf 'currency=EUR\ninvoice.prefix=INV-\nretry.max=3\n' > /opt/course/12/app.properties
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: billing
  namespace: billing
spec:
  replicas: 1
  selector:
    matchLabels: {app: billing}
  template:
    metadata:
      labels: {app: billing}
    spec:
      containers:
      - name: app
        image: nginx:1.25-alpine
YAML
exit 0
