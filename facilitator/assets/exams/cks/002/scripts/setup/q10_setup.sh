#!/bin/bash
# Q10: four bare Pods, two with old (vulnerable) images
kubectl delete namespace scan --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace scan >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: web-legacy, namespace: scan}
spec:
  terminationGracePeriodSeconds: 2
  containers: [{name: c, image: "nginx:1.19"}]
---
apiVersion: v1
kind: Pod
metadata: {name: httpd-old, namespace: scan}
spec:
  terminationGracePeriodSeconds: 2
  containers: [{name: c, image: "httpd:2.4.39"}]
---
apiVersion: v1
kind: Pod
metadata: {name: toolbox, namespace: scan}
spec:
  terminationGracePeriodSeconds: 2
  containers: [{name: c, image: "busybox:1.37", command: ["sleep", "infinity"]}]
---
apiVersion: v1
kind: Pod
metadata: {name: infra, namespace: scan}
spec:
  terminationGracePeriodSeconds: 2
  containers: [{name: c, image: "registry.k8s.io/pause:3.10"}]
YAML
exit 0
