#!/bin/bash
# Q2: a working metrics-server and a Deployment with memory requests.
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
if ! kubectl -n kube-system get deploy metrics-server >/dev/null 2>&1; then
    retry kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.7.2/components.yaml >/dev/null
fi
kubectl -n kube-system get deploy metrics-server -o json | jq -e '.spec.template.spec.containers[0].args | index("--kubelet-insecure-tls")' >/dev/null || \
  kubectl -n kube-system patch deployment metrics-server --type=json -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null
kubectl delete namespace hpa2 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace hpa2 >/dev/null
kubectl -n hpa2 create deployment api --image=nginx:1.25-alpine --replicas=2 >/dev/null
kubectl -n hpa2 set resources deploy/api --requests=cpu=50m,memory=64Mi >/dev/null
exit 0
