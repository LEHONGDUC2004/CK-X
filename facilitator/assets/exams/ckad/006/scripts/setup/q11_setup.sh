#!/bin/bash
# Q11: no Backup CRD yet; empty namespace backups6.
kubectl delete crd backups.ops.example.com --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete namespace backups6 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace backups6 >/dev/null
exit 0
