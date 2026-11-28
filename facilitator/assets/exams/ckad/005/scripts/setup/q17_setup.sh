#!/bin/bash
# Q17: wrong ConfigMap key, wrong Secret name, runAsNonRoot with an image that runs as root.
kubectl delete namespace orders --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace orders >/dev/null
kubectl -n orders create configmap orders-config --from-literal=DB_HOST=orders-db >/dev/null
kubectl -n orders create configmap orders-www --from-literal=index.html=orders-ok --from-literal=health=ok >/dev/null
kubectl -n orders create secret generic orders-cert --from-literal=tls.crt=CERT-ORDERS --from-literal=tls.key=KEY-ORDERS >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: orders, namespace: orders}
spec:
  replicas: 2
  selector:
    matchLabels: {app: orders}
  template:
    metadata:
      labels: {app: orders}
    spec:
      securityContext:
        runAsNonRoot: true
      volumes:
      - name: www
        configMap: {name: orders-www}
      - name: tls
        secret: {secretName: orders-tls}
      containers:
      - name: orders
        image: busybox:1.36
        command: ["httpd", "-f", "-p", "8080", "-h", "/www"]
        env:
        - name: DB_HOST
          valueFrom:
            configMapKeyRef: {name: orders-config, key: db_host}
        volumeMounts:
        - {name: www, mountPath: /www}
        - {name: tls, mountPath: /etc/tls, readOnly: true}
        readinessProbe:
          httpGet: {path: /health, port: 8080}
          periodSeconds: 5
YAML
exit 0
