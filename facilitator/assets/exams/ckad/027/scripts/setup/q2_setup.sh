#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ns(){ kubectl create namespace "$1" --dry-run=client -o yaml | kubectl apply -f - >/dev/null 2>&1 || true; }
ns drill-svc
kubectl -n drill-svc delete svc shop shop-public --ignore-not-found >/dev/null 2>&1
kubectl apply -f - >/dev/null <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata: {name: shop, namespace: drill-svc}
spec:
  replicas: 2
  selector: {matchLabels: {app: shop-frontend}}
  template:
    metadata: {labels: {app: shop-frontend}}
    spec:
      containers:
      - name: web
        image: nginx:1.25
        command: ["/bin/sh","-c","sed -i 's/listen  *80;/listen 8080;/' /etc/nginx/conf.d/default.conf && exec nginx -g 'daemon off;'"]
        ports: [{containerPort: 8080, name: http}]
Y
exit 0
