#!/bin/bash
# Bare Pods are pinned to cluster1-worker: Q1 drains cluster1-worker2 without --force.
kubectl delete namespace svc5 dev5 qa5 --ignore-not-found --wait=true >/dev/null 2>&1
for ns in svc5 dev5 qa5; do kubectl create namespace $ns >/dev/null; done
for _n in svc5 dev5 qa5; do for _ in $(seq 1 30); do kubectl -n $_n get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done; done  # ckx-wait-sa: bare Pods need the default ServiceAccount
kubectl label namespace dev5 env=dev >/dev/null; kubectl label namespace qa5 env=qa >/dev/null
kubectl -n svc5 run web --image=nginx:1.25-alpine --labels=app=web --overrides='{"spec":{"nodeSelector":{"kubernetes.io/hostname":"cluster1-worker"}}}' >/dev/null
for ns in dev5 qa5; do kubectl -n $ns run client --image=curlimages/curl:8.11.0 --overrides='{"spec":{"nodeSelector":{"kubernetes.io/hostname":"cluster1-worker"}}}' --command -- sh -c 'while true; do sleep 3600; done' >/dev/null; done
for ns in svc5 dev5 qa5; do kubectl -n $ns wait --for=condition=Ready pod --all --timeout=120s >/dev/null 2>&1; done
exit 0
