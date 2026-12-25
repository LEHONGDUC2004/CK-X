#!/bin/bash
# Q11: Pods share one hostPath directory. Old per-Pod directories do not matter: the check looks for the current Pod names.
kubectl delete namespace collect11 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace collect11 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: collector, namespace: collect11}
spec:
  replicas: 2
  selector: {matchLabels: {app: collector}}
  template:
    metadata: {labels: {app: collector}}
    spec:
      nodeSelector: {kubernetes.io/hostname: cluster1-worker}
      volumes: [{name: out, hostPath: {path: /var/lib/collector, type: DirectoryOrCreate}}]
      containers:
      - name: collector
        image: busybox:1.36
        command: ["sh", "-c", "while true; do date >> /out/out.log; sleep 5; done"]
        volumeMounts: [{name: out, mountPath: /out}]
YAML
exit 0
