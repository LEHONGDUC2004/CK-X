#!/bin/bash
# Q13: an API client that lists Deployments with its ServiceAccount token.
kubectl delete namespace apps --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace apps >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: deployer, namespace: apps}
spec:
  replicas: 1
  selector:
    matchLabels: {app: deployer}
  template:
    metadata:
      labels: {app: deployer}
    spec:
      containers:
      - name: client
        image: curlimages/curl:8.11.0
        command:
        - sh
        - -c
        - |
          T=/var/run/secrets/kubernetes.io/serviceaccount
          while true; do
            c=$(curl -s -o /dev/null -w '%{http_code}' --cacert $T/ca.crt -H "Authorization: Bearer $(cat $T/token)" \
                https://kubernetes.default.svc/apis/apps/v1/namespaces/apps/deployments)
            if [ "$c" = 200 ]; then echo "OK: listed deployments"; else echo "Forbidden: list deployments returned HTTP $c"; fi
            sleep 5
          done
YAML
exit 0
