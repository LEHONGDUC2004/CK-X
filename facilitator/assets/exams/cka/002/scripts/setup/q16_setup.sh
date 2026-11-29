#!/bin/bash
# Q16: kube-scheduler image tag that does not exist; then a Deployment is created.
m=/etc/kubernetes/manifests/kube-scheduler.yaml
node-exec cluster3-control-plane "sed -i 's#kube-scheduler:v1.37.80#kube-scheduler:v1.37.0#' $m"
for _ in $(seq 1 40); do kubectl -n kube-system get pod kube-scheduler-cluster3-control-plane -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null | grep -q true && break; sleep 3; done
kubectl delete namespace pending16 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace pending16 >/dev/null
node-exec cluster3-control-plane "sed -i 's#kube-scheduler:v1.37.0\$#kube-scheduler:v1.37.80#' $m"
sleep 20
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: pending-app, namespace: pending16}
spec:
  replicas: 2
  selector: {matchLabels: {app: pending-app}}
  template:
    metadata: {labels: {app: pending-app}}
    spec:
      nodeSelector: {node-role.kubernetes.io/control-plane: ""}
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: app, image: nginx:1.25-alpine}]
YAML
exit 0
