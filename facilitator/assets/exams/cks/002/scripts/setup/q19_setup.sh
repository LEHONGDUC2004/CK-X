#!/bin/bash
# Q19: three hostNetwork Deployments pinned to cluster3-worker; "report-gen" listens on TCP 6666 (scripts are base64 on purpose)
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
mkdir -p /opt/course/19
rm -f /opt/course/19/listener.txt
chown -R candidate: /opt/course/19 2>/dev/null || true
kubectl delete namespace batch-jobs --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace batch-jobs >/dev/null
a=$(printf 'while true; do nc -l -p 6666 >/dev/null 2>&1; done' | base64 -w0)
b=$(printf 'while true; do nc -l -p 6667 >/dev/null 2>&1; done' | base64 -w0)
c=$(printf 'while true; do date >> /tmp/q.log; sleep 5; done' | base64 -w0)
for d in report-gen:$a cache-sync:$b queue-worker:$c; do
  n=${d%%:*}; s=${d#*:}
  retry kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata: {name: $n, namespace: batch-jobs}
spec:
  replicas: 1
  selector: {matchLabels: {app: $n}}
  template:
    metadata: {labels: {app: $n}}
    spec:
      terminationGracePeriodSeconds: 2
      hostNetwork: true
      nodeSelector: {kubernetes.io/hostname: cluster3-worker}
      containers:
      - name: main
        image: busybox:1.37
        command: ["sh", "-c", "echo $s | base64 -d | sh"]
YAML
done
for n in report-gen cache-sync queue-worker; do kubectl -n batch-jobs rollout status deploy/$n --timeout=120s >/dev/null 2>&1; done
exit 0
