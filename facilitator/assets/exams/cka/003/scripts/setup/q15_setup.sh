#!/bin/bash
# Q15: the API server talks to kubelets with its serving certificate, which kubelets do not authorize.
m=/etc/kubernetes/manifests/kube-apiserver.yaml
node-exec cluster3-control-plane "sed -i 's#--kubelet-client-certificate=/etc/kubernetes/pki/apiserver.crt#--kubelet-client-certificate=/etc/kubernetes/pki/apiserver-kubelet-client.crt#; s#--kubelet-client-key=/etc/kubernetes/pki/apiserver.key#--kubelet-client-key=/etc/kubernetes/pki/apiserver-kubelet-client.key#' $m"
sleep 5; for _ in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
kubectl delete namespace logs15 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace logs15 >/dev/null
for _n in logs15; do for _ in $(seq 1 30); do kubectl -n $_n get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done; done  # ckx-wait-sa: bare Pods need the default ServiceAccount
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: logger15, namespace: logs15}
spec:
  nodeSelector: {node-role.kubernetes.io/control-plane: ""}
  tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
  containers: [{name: logger, image: busybox:1.36, command: ["sh", "-c", "while true; do echo tick; sleep 5; done"]}]
YAML
kubectl -n logs15 wait --for=condition=Ready pod/logger15 --timeout=120s >/dev/null 2>&1
node-exec cluster3-control-plane "sed -i 's#--kubelet-client-certificate=/etc/kubernetes/pki/apiserver-kubelet-client.crt#--kubelet-client-certificate=/etc/kubernetes/pki/apiserver.crt#; s#--kubelet-client-key=/etc/kubernetes/pki/apiserver-kubelet-client.key#--kubelet-client-key=/etc/kubernetes/pki/apiserver.key#' $m"
sleep 20; for _ in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
exit 0
