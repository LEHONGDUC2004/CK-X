#!/bin/bash
# Q11: one of three Deployments burns CPU.
kubectl delete namespace crunchers --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace crunchers >/dev/null
rm -rf /opt/course/11 && mkdir -p /opt/course/11
for d in idle-a idle-b hog; do
    if [[ $d == hog ]]; then c='i=0; while true; do i=$((i+1)); [ $((i % 200000)) -eq 0 ] && echo "processing batch $i"; done'
    else c='while true; do echo "waiting for work"; sleep 10; done'; fi
    kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $d, namespace: crunchers}
spec:
  replicas: 1
  selector:
    matchLabels: {app: $d}
  template:
    metadata:
      labels: {app: $d}
    spec:
      containers:
      - name: worker
        image: busybox:1.36
        command: ["sh", "-c", '$c']
        resources:
          limits: {cpu: 300m}
YAML
done
exit 0
