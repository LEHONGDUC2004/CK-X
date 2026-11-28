#!/bin/bash
# Q20: etcd peer port, a serving certificate that does not exist, scheduler kubeconfig that does not exist.
A=/etc/kubernetes/manifests/kube-apiserver.yaml; K=/etc/kubernetes/manifests/kube-scheduler.yaml
node-exec cluster3-control-plane "sed -i 's#--etcd-servers=https://127.0.0.1:2380#--etcd-servers=https://127.0.0.1:2379#; s#--tls-cert-file=/etc/kubernetes/pki/apiserver-new.crt#--tls-cert-file=/etc/kubernetes/pki/apiserver.crt#' $A; sed -i 's#--kubeconfig=/etc/kubernetes/scheduler-old.conf#--kubeconfig=/etc/kubernetes/scheduler.conf#' $K"
sleep 5; for _ in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
for _ in $(seq 1 30); do kubectl -n kube-system get pod kube-scheduler-cluster3-control-plane -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null | grep -q true && break; sleep 3; done
kubectl delete namespace canary20 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace canary20 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: canary20, namespace: canary20}
spec:
  replicas: 0
  selector: {matchLabels: {app: canary20}}
  template:
    metadata: {labels: {app: canary20}}
    spec:
      nodeSelector: {node-role.kubernetes.io/control-plane: ""}
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: app, image: nginx:1.25-alpine}]
YAML
node-exec cluster3-control-plane "sed -i 's#--kubeconfig=/etc/kubernetes/scheduler.conf#--kubeconfig=/etc/kubernetes/scheduler-old.conf#' $K; sed -i 's#--etcd-servers=https://127.0.0.1:2379#--etcd-servers=https://127.0.0.1:2380#; s#--tls-cert-file=/etc/kubernetes/pki/apiserver.crt#--tls-cert-file=/etc/kubernetes/pki/apiserver-new.crt#' $A"
exit 0
