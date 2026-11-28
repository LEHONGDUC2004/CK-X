#!/bin/bash
# Q2: Deployment frontend without placement rules.
kubectl delete namespace spread --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace spread >/dev/null
kubectl -n spread create deployment frontend --image=nginx:1.25-alpine --replicas=4 >/dev/null
# Recreate: the spread is computed without old Pods, so a correct constraint always ends at 2/2.
kubectl -n spread patch deploy frontend -p '{"spec":{"strategy":{"type":"Recreate","rollingUpdate":null}}}' >/dev/null
exit 0
