#!/bin/bash
# Q2: Service db (no backends needed for DNS) and ConfigMap schema.
kubectl delete namespace migrate --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace migrate >/dev/null
kubectl -n migrate create service clusterip db --tcp=5432:5432 >/dev/null
kubectl -n migrate create configmap schema --from-literal=schema.sql='CREATE TABLE orders (id int);' >/dev/null
exit 0
