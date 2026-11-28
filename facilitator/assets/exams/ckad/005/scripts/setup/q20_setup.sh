#!/bin/bash
# Q20: PVC with a StorageClass that does not exist, wrong Secret key, bash in a busybox image.
kubectl delete namespace reports --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace reports >/dev/null
kubectl -n reports create secret generic report-creds --from-literal=token=abc123 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: report-data, namespace: reports}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: local-pathh
  resources: {requests: {storage: 50Mi}}
---
apiVersion: batch/v1
kind: Job
metadata: {name: nightly-report, namespace: reports}
spec:
  backoffLimit: 1
  template:
    spec:
      restartPolicy: Never
      volumes:
      - name: out
        persistentVolumeClaim: {claimName: report-data}
      containers:
      - name: report
        image: busybox:1.36
        command: ["/bin/bash", "-c", "echo \"report for $TOKEN\" > /out/report.txt && cat /out/report.txt"]
        env:
        - name: TOKEN
          valueFrom:
            secretKeyRef: {name: report-creds, key: api-token}
        volumeMounts: [{name: out, mountPath: /out}]
YAML
exit 0
