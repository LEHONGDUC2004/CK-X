#!/bin/bash
# Q13: API server with the default admission plugins.
node-exec cluster3-control-plane "sed -i 's#--enable-admission-plugins=.*#--enable-admission-plugins=NodeRestriction#' /etc/kubernetes/manifests/kube-apiserver.yaml"
sleep 5; for _ in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
kubectl delete namespace edge13 --ignore-not-found --wait=true >/dev/null 2>&1
exit 0
