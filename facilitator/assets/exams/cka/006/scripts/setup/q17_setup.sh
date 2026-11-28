#!/bin/bash
# Q17: a static Pod that needs ~20MB with a limit of 8Mi.
node-exec cluster3-control-plane <<'NODE'
mkdir -p /opt/cka; rm -f /opt/cka/crash.txt
cat > /etc/kubernetes/manifests/warmup.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: warmup, namespace: kube-system}
spec:
  containers:
  - name: warmup
    image: busybox:1.36
    command: ["sh", "-c", "x=$(head -c 20000000 /dev/zero | tr '\\0' a); echo warm; exec sleep 86400"]
    resources: {limits: {memory: 8Mi}}
YAML
NODE
exit 0
