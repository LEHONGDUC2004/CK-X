#!/bin/bash
# Q14: kube-controller-manager with a missing kubeconfig, a missing service account key and an image tag that does not exist.
M=/etc/kubernetes/manifests/kube-controller-manager.yaml
node-exec cluster2-control-plane "sed -i 's#controller-manager-old.conf#controller-manager.conf#; s#/pki/sa-old.key#/pki/sa.key#; s#kube-controller-manager:v1.37.80#kube-controller-manager:v1.37.0#' $M"
for _ in $(seq 1 40); do kubectl -n kube-system get pod kube-controller-manager-cluster2-control-plane -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null | grep -q true && break; sleep 3; done
kubectl delete namespace fresh14 rebuild14 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace rebuild14 >/dev/null
for _ in $(seq 1 20); do kubectl -n rebuild14 get serviceaccount default >/dev/null 2>&1 && break; sleep 2; done
node-exec cluster2-control-plane "sed -i 's#/etc/kubernetes/controller-manager.conf#/etc/kubernetes/controller-manager-old.conf#; s#/pki/sa.key#/pki/sa-old.key#; s#kube-controller-manager:v1.37.0\$#kube-controller-manager:v1.37.80#' $M"
sleep 25
kubectl create namespace fresh14 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: rebuild14, namespace: rebuild14}
spec:
  replicas: 2
  selector: {matchLabels: {app: rebuild14}}
  template:
    metadata: {labels: {app: rebuild14}}
    spec:
      nodeSelector: {node-role.kubernetes.io/control-plane: ""}
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: app, image: nginx:1.25-alpine}]
YAML
exit 0
