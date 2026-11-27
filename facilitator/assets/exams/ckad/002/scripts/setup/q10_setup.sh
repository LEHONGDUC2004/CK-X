#!/bin/bash
# Q10: five Pods, one crashes because its ConfigMap key has a typo.
kubectl delete namespace kitchen --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace kitchen >/dev/null
rm -rf /opt/course/10 && mkdir -p /opt/course/10
for p in fridge sink stove mixer; do
    kubectl run $p -n kitchen --image=busybox:1.36 --labels=app=$p --command -- sleep 1d >/dev/null
done
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: oven-config
  namespace: kitchen
data:
  temprature: "180"
---
apiVersion: v1
kind: Pod
metadata:
  name: oven
  namespace: kitchen
  labels: {app: oven}
spec:
  containers:
  - name: oven
    image: busybox:1.36
    command: ["sh", "-c", "test -f /etc/oven/temperature || { echo \"ERROR: /etc/oven/temperature not found\"; exit 1; }; echo \"heating to $(cat /etc/oven/temperature)\"; sleep 1d"]
    volumeMounts:
    - name: config
      mountPath: /etc/oven
  volumes:
  - name: config
    configMap:
      name: oven-config
YAML
exit 0
