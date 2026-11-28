#!/bin/bash
# Q19: serviceName mismatch, StorageClass that does not exist, readiness on the wrong port.
kubectl delete namespace kv --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace kv >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: kv-conf, namespace: kv}
data:
  default.conf: |
    server { listen 6379; location / { return 200 "kv-ok\n"; } }
---
apiVersion: v1
kind: Service
metadata: {name: kv, namespace: kv}
spec:
  clusterIP: None
  selector: {app: kv}
  ports: [{port: 6379}]
---
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: kv, namespace: kv}
spec:
  serviceName: kv-headless
  replicas: 3
  selector:
    matchLabels: {app: kv}
  template:
    metadata:
      labels: {app: kv}
    spec:
      containers:
      - name: kv
        image: nginx:1.25-alpine
        ports: [{containerPort: 6379}]
        readinessProbe:
          tcpSocket: {port: 6380}
          periodSeconds: 5
        volumeMounts:
        - {name: conf, mountPath: /etc/nginx/conf.d}
        - {name: data, mountPath: /data}
      volumes: [{name: conf, configMap: {name: kv-conf}}]
  volumeClaimTemplates:
  - metadata: {name: data}
    spec:
      accessModes: [ReadWriteOnce]
      storageClassName: fast
      resources: {requests: {storage: 10Mi}}
YAML
exit 0
