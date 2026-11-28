#!/bin/bash
kubectl delete namespace crawl5 cloud5 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace crawl5 >/dev/null; kubectl create namespace cloud5 >/dev/null
for _n in crawl5 cloud5; do for _ in $(seq 1 30); do kubectl -n $_n get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done; done  # ckx-wait-sa: bare Pods need the default ServiceAccount
kubectl -n cloud5 run metadata --image=nginx:1.25-alpine >/dev/null
kubectl -n cloud5 run public --image=nginx:1.25-alpine >/dev/null
kubectl -n crawl5 run crawler --image=curlimages/curl:8.11.0 --command -- sh -c 'while true; do sleep 3600; done' >/dev/null
kubectl -n cloud5 wait --for=condition=Ready pod/metadata pod/public --timeout=120s >/dev/null 2>&1
kubectl -n crawl5 wait --for=condition=Ready pod/crawler --timeout=120s >/dev/null 2>&1
exit 0
