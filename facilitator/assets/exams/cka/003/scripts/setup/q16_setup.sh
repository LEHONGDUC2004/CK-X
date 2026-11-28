#!/bin/bash
# Q16: kube-scheduler is started with a --config file that does not exist.
m=/etc/kubernetes/manifests/kube-scheduler.yaml
node-exec cluster3-control-plane "sed -i '/--config=\/etc\/kubernetes\/scheduler-config.yaml/d' $m"
for _ in $(seq 1 40); do kubectl -n kube-system get pod kube-scheduler-cluster3-control-plane -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null | grep -q true && break; sleep 3; done
kubectl delete namespace waiting16 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace waiting16 >/dev/null
node-exec cluster3-control-plane "sed -i 's#^    - kube-scheduler\$#    - kube-scheduler\n    - --config=/etc/kubernetes/scheduler-config.yaml#' $m"
sleep 20
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: waiting16, namespace: waiting16}
spec:
  replicas: 2
  selector: {matchLabels: {app: waiting16}}
  template:
    metadata: {labels: {app: waiting16}}
    spec:
      nodeSelector: {node-role.kubernetes.io/control-plane: ""}
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: app, image: nginx:1.25-alpine}]
YAML
exit 0
