#!/bin/bash
# Q16: kube-controller-manager points at a kubeconfig that does not exist; then a Deployment is created.
wait_kcm() { for _ in $(seq 1 40); do kubectl -n kube-system get pod kube-controller-manager-cluster3-control-plane -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null | grep -q true && return; sleep 3; done; }
node-exec cluster3-control-plane "sed -i 's#--kubeconfig=/etc/kubernetes/controller-manager.conf.old#--kubeconfig=/etc/kubernetes/controller-manager.conf#' /etc/kubernetes/manifests/kube-controller-manager.yaml"
wait_kcm
kubectl delete namespace recover --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace recover >/dev/null
node-exec cluster3-control-plane "sed -i 's#--kubeconfig=/etc/kubernetes/controller-manager.conf\$#--kubeconfig=/etc/kubernetes/controller-manager.conf.old#' /etc/kubernetes/manifests/kube-controller-manager.yaml"
sleep 25
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: recover, namespace: recover}
spec:
  replicas: 2
  selector: {matchLabels: {app: recover}}
  template:
    metadata: {labels: {app: recover}}
    spec:
      nodeSelector: {node-role.kubernetes.io/control-plane: ""}
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: app, image: nginx:1.25-alpine}]
YAML
exit 0
