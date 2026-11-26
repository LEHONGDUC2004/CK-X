#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
mkdir -p /home/candidate/web
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=web.k8s.local" \
  -addext "subjectAltName=DNS:web.k8s.local" \
  -keyout /home/candidate/web/web.k8s.local.key -out /home/candidate/web/web.k8s.local.crt >/dev/null 2>&1
chown -R candidate: /home/candidate/web 2>/dev/null || true
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Namespace
metadata: {name: secure-web}
---
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata: {name: nginx}
spec: {controller: k8s.io/ingress-nginx}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: web, namespace: secure-web}
spec:
  replicas: 1
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      containers: [{name: nginx, image: nginx:1.27-alpine, ports: [{containerPort: 80}]}]
---
apiVersion: v1
kind: Service
metadata: {name: web, namespace: secure-web}
spec:
  selector: {app: web}
  ports: [{port: 80}]
EOF
exit 0
