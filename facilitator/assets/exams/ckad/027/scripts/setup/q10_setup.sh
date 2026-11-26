#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ns(){ kubectl create namespace "$1" --dry-run=client -o yaml | kubectl apply -f - >/dev/null 2>&1 || true; }
ns drill-net
ns drill-monitoring
kubectl label namespace drill-monitoring purpose=monitoring --overwrite >/dev/null 2>&1
kubectl -n drill-net delete networkpolicy --all --ignore-not-found >/dev/null 2>&1
kubectl apply -f - >/dev/null <<'Y'
apiVersion: v1
kind: Pod
metadata: {name: db, namespace: drill-net, labels: {app: db}}
spec:
  containers: [{name: db, image: busybox, command: ["sleep","3600"]}]
---
apiVersion: v1
kind: Pod
metadata: {name: api, namespace: drill-net, labels: {role: api}}
spec:
  containers: [{name: api, image: busybox, command: ["sleep","3600"]}]
---
apiVersion: v1
kind: Pod
metadata: {name: intruder, namespace: drill-net, labels: {role: other}}
spec:
  containers: [{name: x, image: busybox, command: ["sleep","3600"]}]
---
apiVersion: v1
kind: Pod
metadata: {name: prober, namespace: drill-monitoring, labels: {app: prober}}
spec:
  containers: [{name: x, image: busybox, command: ["sleep","3600"]}]
Y
exit 0
