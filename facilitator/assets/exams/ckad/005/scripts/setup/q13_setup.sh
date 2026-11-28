#!/bin/bash
# Q13: LimitRange with max and maxLimitRequestRatio; the Pod in the file breaks both.
kubectl delete namespace batch-limits --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace batch-limits >/dev/null
rm -rf /opt/course/13 && mkdir -p /opt/course/13 /var/lib/ckx
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: LimitRange
metadata: {name: limits, namespace: batch-limits}
spec:
  limits:
  - type: Container
    min: {cpu: 100m, memory: 64Mi}
    max: {cpu: 500m, memory: 256Mi}
    maxLimitRequestRatio: {cpu: "2"}
    default: {cpu: 200m, memory: 128Mi}
    defaultRequest: {cpu: 100m, memory: 64Mi}
YAML
kubectl get limitrange limits -n batch-limits -o json | jq -c .spec > /var/lib/ckx/q13-limits.json
cat > /opt/course/13/pod.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: batch-runner
  namespace: batch-limits
spec:
  containers:
  - name: runner
    image: busybox:1.36
    command: ["sh", "-c", "sleep 86400"]
    resources:
      requests:
        cpu: 100m
        memory: 64Mi
      limits:
        cpu: 800m
        memory: 512Mi
YAML
exit 0
