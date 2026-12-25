#!/bin/bash
# Q10: the container fills ~50MB of memory with a 32Mi limit.
kubectl delete namespace oom --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace oom >/dev/null
rm -rf /opt/course/10 && mkdir -p /opt/course/10 /var/lib/ckx
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: cache-warm, namespace: oom}
spec:
  replicas: 1
  selector:
    matchLabels: {app: cache-warm}
  template:
    metadata:
      labels: {app: cache-warm}
    spec:
      containers:
      - name: warm
        image: busybox:1.36
        command: ["sh", "-c", "x=$(head -c 50000000 /dev/zero | tr '\\0' a); echo warmed; exec sleep 86400"]
        resources:
          requests: {memory: 16Mi}
          limits: {memory: 32Mi}
YAML
kubectl get deploy cache-warm -n oom -o json | jq -cS '.spec.template.spec.containers[0] | [.image,.command,.args]' > /var/lib/ckx/q10-container
exit 0
