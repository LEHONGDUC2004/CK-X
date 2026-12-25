#!/bin/bash
# Q3: five bare Pods; privileged, hostNetwork and hostPath violate baseline, web and cache do not.
kubectl delete namespace legacy-apps --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace legacy-apps >/dev/null
for _ in $(seq 1 30); do kubectl -n legacy-apps get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: web, namespace: legacy-apps}
spec:
  containers: [{name: web, image: busybox:1.37, command: ["sleep", "infinity"]}]
---
apiVersion: v1
kind: Pod
metadata: {name: cache, namespace: legacy-apps}
spec:
  containers: [{name: cache, image: busybox:1.37, command: ["sleep", "infinity"], securityContext: {runAsUser: 0}}]
---
apiVersion: v1
kind: Pod
metadata: {name: debug, namespace: legacy-apps}
spec:
  containers: [{name: debug, image: busybox:1.37, command: ["sleep", "infinity"], securityContext: {privileged: true}}]
---
apiVersion: v1
kind: Pod
metadata: {name: netmon, namespace: legacy-apps}
spec:
  hostNetwork: true
  containers: [{name: netmon, image: busybox:1.37, command: ["sleep", "infinity"]}]
---
apiVersion: v1
kind: Pod
metadata: {name: logsync, namespace: legacy-apps}
spec:
  containers:
  - name: logsync
    image: busybox:1.37
    command: ["sleep", "infinity"]
    volumeMounts: [{name: hostlogs, mountPath: /host-logs}]
  volumes: [{name: hostlogs, hostPath: {path: /var/log}}]
YAML
kubectl -n legacy-apps wait pod --all --for=condition=Ready --timeout=120s >/dev/null 2>&1
rm -rf /opt/course/3; mkdir -p /opt/course/3
exit 0
