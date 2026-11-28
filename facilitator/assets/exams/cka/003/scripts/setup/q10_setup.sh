#!/bin/bash
kubectl delete namespace sts10 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace sts10 >/dev/null
kubectl -n sts10 create service clusterip ledger10 --clusterip=None --tcp=80:80 >/dev/null
kubectl -n sts10 set selector service ledger10 app=ledger10 >/dev/null
exit 0
