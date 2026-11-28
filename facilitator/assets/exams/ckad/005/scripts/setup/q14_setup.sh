#!/bin/bash
# Q14: Secret keys mounted one by one with subPath, so updates never reach the Pod.
kubectl delete namespace notify --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace notify >/dev/null
kubectl -n notify create secret generic smtp --from-literal=user=mailer --from-literal=password=old-pass >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: notifier, namespace: notify}
spec:
  replicas: 1
  selector:
    matchLabels: {app: notifier}
  template:
    metadata:
      labels: {app: notifier}
    spec:
      volumes:
      - name: smtp
        secret: {secretName: smtp}
      containers:
      - name: notifier
        image: busybox:1.36
        command: ["sh", "-c", "exec sleep 86400"]
        volumeMounts:
        - {name: smtp, mountPath: /etc/smtp/user, subPath: user}
        - {name: smtp, mountPath: /etc/smtp/password, subPath: password}
YAML
exit 0
