#!/bin/bash
kubectl delete deployment legacy -n default --ignore-not-found >/dev/null 2>&1
node-exec cluster2-control-plane <<'NODE'
cat > /etc/kubernetes/manifests/legacy.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: legacy
  namespace: default
  labels: {app: legacy, tier: old}
spec:
  containers:
  - name: legacy
    image: busybox:1.36
    command: ["sh", "-c", "echo mode=$MODE; exec sleep 86400"]
    env: [{name: MODE, value: compat}]
YAML
NODE
for _ in $(seq 1 30); do kubectl get pod legacy-cluster2-control-plane -n default >/dev/null 2>&1 && break; sleep 2; done
exit 0
