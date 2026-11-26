#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl create namespace nginx-static --dry-run=client -o yaml | kubectl apply -f -
tmp=$(mktemp -d)
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=ckaquestion.k8s.local" \
  -keyout $tmp/tls.key -out $tmp/tls.crt >/dev/null 2>&1
kubectl -n nginx-static create secret tls nginx-tls --cert=$tmp/tls.crt --key=$tmp/tls.key --dry-run=client -o yaml | kubectl apply -f -
rm -rf $tmp
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata: {name: nginx-config, namespace: nginx-static}
data:
  nginx.conf: |
    events {}
    http {
      server {
        listen 443 ssl;
        server_name ckaquestion.k8s.local;
        ssl_certificate     /etc/nginx/tls/tls.crt;
        ssl_certificate_key /etc/nginx/tls/tls.key;
        ssl_protocols TLSv1.3;
        location / {
          return 200 "nginx-static ok\n";
        }
      }
    }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: nginx-static, namespace: nginx-static}
spec:
  replicas: 2
  selector: {matchLabels: {app: nginx-static}}
  template:
    metadata: {labels: {app: nginx-static}}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports: [{containerPort: 443}]
        volumeMounts:
        - {name: config, mountPath: /etc/nginx/nginx.conf, subPath: nginx.conf}
        - {name: tls, mountPath: /etc/nginx/tls, readOnly: true}
      volumes:
      - name: config
        configMap: {name: nginx-config}
      - name: tls
        secret: {secretName: nginx-tls}
---
apiVersion: v1
kind: Service
metadata: {name: nginx-static, namespace: nginx-static}
spec:
  selector: {app: nginx-static}
  ports: [{port: 443, targetPort: 443}]
EOF
exit 0
