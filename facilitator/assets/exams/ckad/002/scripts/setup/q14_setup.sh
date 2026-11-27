#!/bin/bash
# Q14: app lists Pods through the API with the default ServiceAccount and gets 403.
kubectl delete namespace reports --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace reports >/dev/null
rm -rf /opt/course/14 && mkdir -p /opt/course/14
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reporter
  namespace: reports
spec:
  replicas: 1
  selector:
    matchLabels: {app: reporter}
  template:
    metadata:
      labels: {app: reporter}
    spec:
      containers:
      - name: reporter
        image: curlimages/curl:8.11.0
        command: ["sh", "-c"]
        args:
        - |
          SA=/var/run/secrets/kubernetes.io/serviceaccount
          while true; do
            r=$(curl -s --cacert $SA/ca.crt -H "Authorization: Bearer $(cat $SA/token)" https://kubernetes.default.svc/api/v1/namespaces/reports/pods)
            echo "$(date +%T) $(echo "$r" | grep -o '"kind": *"[A-Za-z]*"' | head -1) $(echo "$r" | grep -oE '"message": *"([^"\\]|\\.)*"' | head -1)"
            sleep 5
          done
YAML
exit 0
