#!/bin/bash
# Q8: SA ci-bot in cicd is cluster-admin through a ClusterRoleBinding.
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
kubectl delete clusterrolebinding ci-bot-admin --ignore-not-found >/dev/null 2>&1
kubectl delete namespace cicd --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace cicd >/dev/null
for _ in $(seq 1 30); do kubectl -n cicd get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done
kubectl -n cicd create serviceaccount ci-bot >/dev/null
kubectl create clusterrolebinding ci-bot-admin --clusterrole=cluster-admin --serviceaccount=cicd:ci-bot >/dev/null
kubectl -n cicd create deployment web --image=nginx:1.27-alpine >/dev/null
exit 0
