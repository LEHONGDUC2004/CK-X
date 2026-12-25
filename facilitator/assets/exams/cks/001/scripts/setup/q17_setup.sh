#!/bin/bash
# Q17: five bare Pods in immutable; frontend and cache are immutable, agent / worker / sidecar-app are not.
wait_api(){ for i in $(seq 1 100); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
kubectl delete namespace immutable --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace immutable >/dev/null
for _ in $(seq 1 30); do kubectl -n immutable get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: frontend, namespace: immutable}
spec:
  containers: [{name: web, image: busybox:1.37, command: ["sleep", "infinity"], securityContext: {readOnlyRootFilesystem: true}}]
---
apiVersion: v1
kind: Pod
metadata: {name: cache, namespace: immutable}
spec:
  containers:
  - {name: cache, image: busybox:1.37, command: ["sleep", "infinity"], securityContext: {readOnlyRootFilesystem: true, privileged: false}}
  - {name: exporter, image: busybox:1.37, command: ["sleep", "infinity"], securityContext: {readOnlyRootFilesystem: true}}
---
apiVersion: v1
kind: Pod
metadata: {name: agent, namespace: immutable}
spec:
  containers: [{name: agent, image: busybox:1.37, command: ["sleep", "infinity"], securityContext: {readOnlyRootFilesystem: true, privileged: true}}]
---
apiVersion: v1
kind: Pod
metadata: {name: worker, namespace: immutable}
spec:
  containers: [{name: worker, image: busybox:1.37, command: ["sleep", "infinity"], securityContext: {readOnlyRootFilesystem: false}}]
---
apiVersion: v1
kind: Pod
metadata: {name: sidecar-app, namespace: immutable}
spec:
  containers:
  - {name: main, image: busybox:1.37, command: ["sleep", "infinity"], securityContext: {readOnlyRootFilesystem: true}}
  - {name: logger, image: busybox:1.37, command: ["sleep", "infinity"]}
YAML
kubectl -n immutable wait pod --all --for=condition=Ready --timeout=120s >/dev/null 2>&1
exit 0
