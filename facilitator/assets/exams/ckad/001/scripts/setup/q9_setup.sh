#!/bin/bash
# Q9: app needs ~25s to start; the liveness probe kills it before it is ready.
kubectl delete namespace startup --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace startup >/dev/null
mkdir -p /var/lib/ckx
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: slowstart, namespace: startup}
spec:
  replicas: 1
  selector:
    matchLabels: {app: slowstart}
  template:
    metadata:
      labels: {app: slowstart}
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "echo warming up; sleep 25; touch /tmp/ready; echo ready; sleep 1d"]
        livenessProbe:
          exec:
            command: ["cat", "/tmp/ready"]
          initialDelaySeconds: 5
          periodSeconds: 5
          failureThreshold: 2
YAML
kubectl get deploy slowstart -n startup -o json | jq -cS '.spec.template.spec.containers[0].livenessProbe' > /var/lib/ckx/q9-liveness.json
exit 0
