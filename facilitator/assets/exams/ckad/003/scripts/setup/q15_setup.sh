#!/bin/bash
# Q15: Deployment vault-client needs a Vault-audience token.
kubectl delete namespace vault-demo --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace vault-demo >/dev/null
kubectl -n vault-demo create sa vault-client >/dev/null
kubectl -n vault-demo create deployment vault-client --image=busybox:1.36 -- sleep 1d >/dev/null
exit 0
