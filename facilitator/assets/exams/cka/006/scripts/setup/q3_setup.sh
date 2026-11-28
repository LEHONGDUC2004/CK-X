#!/bin/bash
kubectl delete namespace perm3 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace perm3 >/dev/null
for _ in $(seq 1 30); do kubectl -n perm3 get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done  # ckx-wait-sa: bare Pods need the default ServiceAccount
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: data, namespace: perm3}
spec: {accessModes: [ReadWriteOnce], storageClassName: standard, resources: {requests: {storage: 16Mi}}}
---
# local-path creates the directory with mode 0777 and ignores fsGroup ownership: make it root:2000 0770 first.
apiVersion: v1
kind: Pod
metadata: {name: prep, namespace: perm3}
spec:
  restartPolicy: Never
  nodeSelector: {kubernetes.io/hostname: cluster1-worker}  # binds the PV off cluster1-worker2, which Q1 drains
  volumes: [{name: data, persistentVolumeClaim: {claimName: data}}]
  containers: [{name: prep, image: busybox:1.36, command: ["sh", "-c", "chown 0:2000 /data && chmod 0770 /data"], volumeMounts: [{name: data, mountPath: /data}]}]
YAML
for _ in $(seq 1 60); do [[ $(kubectl -n perm3 get pod prep -o jsonpath='{.status.phase}' 2>/dev/null) == Succeeded ]] && break; sleep 2; done
kubectl -n perm3 delete pod prep --wait=false >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: writer, namespace: perm3}
spec:
  replicas: 1
  selector: {matchLabels: {app: writer}}
  template:
    metadata: {labels: {app: writer}}
    spec:
      securityContext: {runAsUser: 1000, runAsGroup: 1000}
      volumes: [{name: data, persistentVolumeClaim: {claimName: data}}]
      containers:
      - name: writer
        image: busybox:1.36
        command: ["sh", "-c", "touch /data/probe && echo writable && exec sleep 86400"]
        volumeMounts: [{name: data, mountPath: /data}]
YAML
exit 0
