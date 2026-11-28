#!/bin/bash
# Q8: busybox httpd; the health CGI answers after 2s, the liveness probe waits 1s.
kubectl delete namespace slowapi --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace slowapi >/dev/null
printf '#!/bin/sh\nsleep 2\necho "Content-Type: text/plain"\necho\necho healthy\n' > /tmp/ckx-q8-health
kubectl -n slowapi create configmap www --from-literal=index.html='slowapi ok' --from-file=health=/tmp/ckx-q8-health >/dev/null
rm -f /tmp/ckx-q8-health
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: slowapi, namespace: slowapi}
spec:
  replicas: 2
  selector:
    matchLabels: {app: slowapi}
  template:
    metadata:
      labels: {app: slowapi}
    spec:
      volumes:
      - name: www
        configMap:
          name: www
          items:
          - {key: index.html, path: index.html}
          - {key: health, path: cgi-bin/health, mode: 0755}
      containers:
      - name: api
        image: busybox:1.36
        command: ["httpd", "-f", "-p", "8080", "-h", "/www"]
        volumeMounts: [{name: www, mountPath: /www}]
        livenessProbe:
          httpGet: {path: /cgi-bin/health, port: 8080}
          periodSeconds: 5
          timeoutSeconds: 1
          failureThreshold: 2
YAML
exit 0
