#!/bin/bash
kubectl delete namespace eph5 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace eph5 >/dev/null
exit 0
