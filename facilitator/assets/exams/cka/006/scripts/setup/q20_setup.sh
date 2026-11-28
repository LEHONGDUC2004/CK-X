#!/bin/bash
# Q20: etcd CA that does not exist, invalid authorization mode, liveness probe on the wrong port.
A=/etc/kubernetes/manifests/kube-apiserver.yaml
node-exec cluster3-control-plane "sed -i 's#--etcd-cafile=/etc/kubernetes/pki/etcd/ca-old.crt#--etcd-cafile=/etc/kubernetes/pki/etcd/ca.crt#; s#--authorization-mode=Node,RBACX#--authorization-mode=Node,RBAC#; /livenessProbe:/,/port:/s#port: 6444#port: probe-port#' $A"
sleep 5; for _ in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
kubectl delete namespace stable20 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace stable20 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: stable20, namespace: stable20}
spec:
  replicas: 0
  selector: {matchLabels: {app: stable20}}
  template:
    metadata: {labels: {app: stable20}}
    spec:
      nodeSelector: {node-role.kubernetes.io/control-plane: ""}
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: app, image: nginx:1.25-alpine}]
YAML
node-exec cluster3-control-plane "sed -i 's#--etcd-cafile=/etc/kubernetes/pki/etcd/ca.crt#--etcd-cafile=/etc/kubernetes/pki/etcd/ca-old.crt#; s#--authorization-mode=Node,RBAC\$#--authorization-mode=Node,RBACX#; /livenessProbe:/,/port:/s#port: probe-port#port: 6444#' $A"
exit 0
