#!/bin/bash
# Q12: container transform reads INPUT, which has a typo; fetch is fine.
kubectl delete namespace etl12 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace etl12 >/dev/null
rm -rf /opt/course/12 && mkdir -p /opt/course/12
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: etl, namespace: etl12}
spec:
  replicas: 1
  selector: {matchLabels: {app: etl}}
  template:
    metadata: {labels: {app: etl}}
    spec:
      volumes: [{name: data, emptyDir: {}}]
      containers:
      - name: fetch
        image: busybox:1.36
        command: ["sh", "-c", "echo 'id,amount' > /data/in.csv; echo fetched; exec sleep 86400"]
        volumeMounts: [{name: data, mountPath: /data}]
      - name: transform
        image: busybox:1.36
        env: [{name: INPUT, value: /data/in.cvs}]
        command: ["sh", "-c", "sleep 2; echo \"reading $INPUT\"; [ -f \"$INPUT\" ] || { echo \"ERROR: input file $INPUT not found (files in /data: $(ls /data))\" >&2; exit 2; }; echo transformed; exec sleep 86400"]
        volumeMounts: [{name: data, mountPath: /data}]
YAML
exit 0
