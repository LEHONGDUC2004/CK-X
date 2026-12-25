#!/bin/bash
# Q20: suspended, scheduled on Feb 31, and running as a ServiceAccount that does not exist.
kubectl delete namespace audit --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace audit >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: batch/v1
kind: CronJob
metadata: {name: audit, namespace: audit}
spec:
  schedule: "0 0 31 2 *"
  suspend: true
  successfulJobsHistoryLimit: 100
  jobTemplate:
    spec:
      backoffLimit: 0
      template:
        spec:
          restartPolicy: Never
          serviceAccountName: reporter
          containers:
          - name: audit
            image: curlimages/curl:8.11.0
            command:
            - sh
            - -c
            - |
              T=/var/run/secrets/kubernetes.io/serviceaccount
              c=$(curl -s -o /tmp/pods -w '%{http_code}' --cacert $T/ca.crt -H "Authorization: Bearer $(cat $T/token)" https://kubernetes.default.svc/api/v1/namespaces/audit/pods)
              if [ "$c" = 200 ]; then echo "listed pods"; else echo "list pods failed: HTTP $c"; exit 1; fi
YAML
exit 0
