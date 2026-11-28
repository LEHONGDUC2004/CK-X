#!/bin/bash
kubectl delete namespace prio2 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace prio2 >/dev/null
for _n in prio2; do for _ in $(seq 1 30); do kubectl -n $_n get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done; done  # ckx-wait-sa: bare Pods need the default ServiceAccount
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: premium}
value: 50000
YAML
for i in 1 2; do kubectl -n prio2 run premium-$i --image=busybox:1.36 --overrides='{"spec":{"priorityClassName":"premium","nodeSelector":{"kubernetes.io/hostname":"cluster1-worker"}}}' -- sh -c 'exec sleep 86400' >/dev/null; done
exit 0
