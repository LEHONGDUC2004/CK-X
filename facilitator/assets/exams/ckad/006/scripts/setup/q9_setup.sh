#!/bin/bash
# Q9: manifests written for batch/v1beta1 and autoscaling/v2beta1.
kubectl delete namespace legacy9 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace legacy9 >/dev/null
kubectl -n legacy9 create deployment api --image=nginx:1.25-alpine >/dev/null
kubectl -n legacy9 set resources deploy/api --requests=cpu=50m >/dev/null
rm -rf /opt/course/9 && mkdir -p /opt/course/9
cat > /opt/course/9/cronjob.yaml <<'YAML'
apiVersion: batch/v1beta1
kind: CronJob
metadata:
  name: cleaner
  namespace: legacy9
spec:
  schedule: "*/30 * * * *"
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: cleaner
            image: busybox:1.36
            command: ["sh", "-c", "echo cleaned"]
YAML
cat > /opt/course/9/hpa.yaml <<'YAML'
apiVersion: autoscaling/v2beta1
kind: HorizontalPodAutoscaler
metadata:
  name: api
  namespace: legacy9
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: api
  minReplicas: 1
  maxReplicas: 3
  metrics:
  - type: Resource
    resource:
      name: cpu
      targetAverageUtilization: 70
YAML
exit 0
