#!/bin/bash
# Q7: webapp manifest has critical kubesec findings (privileged, SYS_ADMIN); the same manifest is applied.
kubectl delete namespace kubesec --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace kubesec >/dev/null
for _ in $(seq 1 30); do kubectl -n kubesec get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done
rm -rf /opt/course/7; mkdir -p /opt/course/7
cat > /opt/course/7/deploy.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: webapp
  namespace: kubesec
spec:
  replicas: 2
  selector:
    matchLabels:
      app: webapp
  template:
    metadata:
      labels:
        app: webapp
    spec:
      hostPID: true
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
        securityContext:
          privileged: true
          allowPrivilegeEscalation: true
          runAsUser: 0
          capabilities:
            add: ["SYS_ADMIN", "NET_BIND_SERVICE"]
YAML
kubectl apply -f /opt/course/7/deploy.yaml >/dev/null || exit 1
kubectl -n kubesec rollout status deploy/webapp --timeout=120s >/dev/null 2>&1
exit 0
