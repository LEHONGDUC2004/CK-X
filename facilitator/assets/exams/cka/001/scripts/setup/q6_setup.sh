#!/bin/bash
# Q6: upstream metrics-server without --kubelet-insecure-tls (kind kubelets serve self-signed certificates).
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
M=https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.7.2/components.yaml
# remove the old metrics API first: an unavailable APIService blocks namespace deletion
kubectl delete apiservice v1beta1.metrics.k8s.io --ignore-not-found >/dev/null 2>&1
kubectl -n kube-system delete deployment metrics-server --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete namespace load --ignore-not-found --wait=true >/dev/null 2>&1
retry kubectl apply -f $M >/dev/null
rm -rf /opt/course/6 && mkdir -p /opt/course/6
kubectl create namespace load >/dev/null
for d in idle-a idle-b; do kubectl -n load create deployment $d --image=busybox:1.36 -- sh -c 'exec sleep 86400' >/dev/null; done
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: burner, namespace: load}
spec:
  replicas: 1
  selector: {matchLabels: {app: burner}}
  template:
    metadata: {labels: {app: burner}}
    spec:
      nodeSelector: {kubernetes.io/hostname: cluster1-worker}  # Q1 drains cluster1-worker2: the Pod name must not change
      containers:
      - name: busybox
        image: busybox:1.36
        command: ["sh", "-c", "while :; do :; done"]
        resources: {requests: {cpu: 50m}, limits: {cpu: 300m}}
YAML
exit 0
