#!/bin/bash
# Q3: main asks proxy for its config at startup; proxy needs 3s to listen.
kubectl delete namespace sidecar --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace sidecar >/dev/null
kubectl -n sidecar create configmap proxy-www --from-literal=config=mode=fast >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: app, namespace: sidecar}
spec:
  replicas: 1
  selector:
    matchLabels: {app: app}
  template:
    metadata:
      labels: {app: app}
    spec:
      volumes:
      - name: www
        configMap: {name: proxy-www}
      containers:
      - name: main
        image: busybox:1.36
        command: ["sh", "-c", "wget -qO /tmp/config -T 2 http://127.0.0.1:8080/config || { echo 'proxy not reachable'; exit 1; }; echo \"loaded $(cat /tmp/config)\"; exec sleep 86400"]
      - name: proxy
        image: busybox:1.36
        command: ["sh", "-c", "sleep 3; exec httpd -f -p 8080 -h /www"]
        volumeMounts: [{name: www, mountPath: /www}]
YAML
mkdir -p /var/lib/ckx
kubectl -n sidecar get deploy app -o json | jq -cS '.spec.template.spec.containers | map({(.name): [.command, .args]}) | add' > /var/lib/ckx/q3-cmd.json
exit 0
