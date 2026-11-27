#!/bin/bash
# Q2: Job manifest to convert into a CronJob.
kubectl delete namespace cron --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace cron >/dev/null
rm -rf /opt/course/2 && mkdir -p /opt/course/2
cat > /opt/course/2/job.yaml <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: report
  namespace: cron
spec:
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: report
        image: busybox:1.36
        command: ["sh", "-c", "echo report generated at $(date)"]
YAML
exit 0
