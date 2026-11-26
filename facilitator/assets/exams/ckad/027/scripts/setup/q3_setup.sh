#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ns(){ kubectl create namespace "$1" --dry-run=client -o yaml | kubectl apply -f - >/dev/null 2>&1 || true; }
ns drill-svc
kubectl apply -f - >/dev/null <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata: {name: cart, namespace: drill-svc}
spec:
  replicas: 2
  selector: {matchLabels: {app: cart}}
  template:
    metadata: {labels: {app: cart, version: v2}}
    spec:
      containers:
      - name: cart
        image: nginx:1.25
        command: ["/bin/sh","-c","sed -i 's/listen  *80;/listen 8080;/' /etc/nginx/conf.d/default.conf && exec nginx -g 'daemon off;'"]
        ports: [{containerPort: 8080, name: web}]
---
apiVersion: v1
kind: Service
metadata: {name: cart-svc, namespace: drill-svc}
spec:
  selector: {app: carts, version: v2}
  ports: [{port: 80, targetPort: 80}]
Y
# Reset a previous fix
kubectl -n drill-svc patch svc cart-svc --type=json -p '[{"op":"replace","path":"/spec/selector","value":{"app":"carts","version":"v2"}},{"op":"replace","path":"/spec/ports","value":[{"port":80,"targetPort":80,"protocol":"TCP"}]}]' >/dev/null 2>&1
exit 0
