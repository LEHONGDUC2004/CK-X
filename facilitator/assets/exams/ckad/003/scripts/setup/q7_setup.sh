#!/bin/bash
# Q7: the app holds a lock on its volume; a RollingUpdate can never finish.
kubectl delete namespace reports-db --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace reports-db >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: reports-data, namespace: reports-db}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: local-path
  resources: {requests: {storage: 100Mi}}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: reports, namespace: reports-db}
spec:
  replicas: 1
  selector:
    matchLabels: {app: reports}
  template:
    metadata:
      labels: {app: reports}
    spec:
      containers:
      - name: reports
        image: busybox:1.36
        env: [{name: VERSION, value: "1"}]
        command: ["sh", "-c", "if [ -f /data/lock ] && [ \"$(cat /data/lock)\" != \"$HOSTNAME\" ]; then echo \"lock held by $(cat /data/lock)\"; exit 1; fi; echo $HOSTNAME > /data/lock; trap 'rm -f /data/lock; exit 0' TERM; echo \"running version $VERSION\"; while true; do sleep 1; done"]
        volumeMounts: [{name: data, mountPath: /data}]
      volumes:
      - name: data
        persistentVolumeClaim: {claimName: reports-data}
YAML
kubectl -n reports-db rollout status deploy reports --timeout=120s >/dev/null 2>&1
kubectl -n reports-db set env deploy/reports VERSION=2 >/dev/null
exit 0
