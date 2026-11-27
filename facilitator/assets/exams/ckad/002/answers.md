# CKAD-002 Real-Exam Simulation — Answers

19 tasks, 100%, weighted like the CKAD curriculum: Design & Build 20, Deployment 20, Observability & Maintenance 15, Environment/Configuration/Security 25, Services & Networking 20. Pass mark of the real exam: 66%.

Every task names its server. Run `ssh <server>` first: each server has its own cluster.

---

## Question 1: Build, save and run an image (6%)

> Server: `ssh ckad9988`

```bash
cd /opt/course/1/image
sed -i 's/^ENV SUN_CIPHER_ID=.*/ENV SUN_CIPHER_ID=5b9c1065-e39d-4a43-a04a-e59bcea3e03f/' Dockerfile
docker build -t sun-cipher:v1 .
docker save sun-cipher:v1 -o /opt/course/1/sun-cipher.tar
docker run -d --name sun-cipher sun-cipher:v1
docker logs sun-cipher > /opt/course/1/logs
```

**Common trap:** editing the Dockerfile after building. Rebuild after every change, then check with `docker image inspect sun-cipher:v1 | grep SUN_CIPHER_ID`.

---

## Question 2: Job to CronJob (5%)

> Server: `ssh ckad9999`

```bash
kubectl create cronjob report -n cron --image=busybox:1.36 --schedule='*/30 * * * *' \
  --dry-run=client -o yaml -- sh -c 'echo report generated at $(date)' > /opt/course/2/cronjob.yaml
vi /opt/course/2/cronjob.yaml
```

Add the fields (container name must stay `report`):

```yaml
spec:
  schedule: "*/30 * * * *"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 2
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      activeDeadlineSeconds: 30
      backoffLimit: 2
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: report
            image: busybox:1.36
            command: ["sh", "-c", "echo report generated at $(date)"]
```

```bash
kubectl apply -f /opt/course/2/cronjob.yaml
kubectl create job report-manual --from=cronjob/report -n cron
kubectl get job report-manual -n cron     # COMPLETIONS 1/1
```

**Common trap:** putting `activeDeadlineSeconds`/`backoffLimit` under `spec` of the CronJob or of the Pod. They belong to `spec.jobTemplate.spec`; `kubectl explain cronjob.spec.jobTemplate.spec` shows them.

---

## Question 3: Log sidecar (5%)

> Server: `ssh ckad9977`

```bash
kubectl -n logging edit deploy logger
```

```yaml
    spec:
      volumes:
      - name: logs
        emptyDir: {}
      containers:
      - name: app
        # ...unchanged...
        volumeMounts:
        - name: logs
          mountPath: /var/log/app
      - name: log-shipper
        image: busybox:1.36
        command: ["tail", "-F", "/var/log/app/app.log"]
        volumeMounts:
        - name: logs
          mountPath: /var/log/app
```

```bash
kubectl -n logging rollout status deploy logger
kubectl -n logging logs deploy/logger -c log-shipper
```

A native sidecar (the same container under `initContainers` with `restartPolicy: Always`) is also accepted.

**Common trap:** mounting the volume only in the sidecar. The app then writes into its own filesystem and the sidecar tails an empty directory.

---

## Question 4: PVC and initContainer (4%)

> Server: `ssh ckad9999`

```yaml
# pvc.yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: catalog-data
  namespace: catalog
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: local-path
  resources:
    requests:
      storage: 1Gi
```

```bash
kubectl apply -f pvc.yaml
kubectl -n catalog edit deploy catalog
```

```yaml
    spec:
      volumes:
      - name: data
        persistentVolumeClaim:
          claimName: catalog-data
      initContainers:
      - name: seed
        image: busybox:1.36
        command: ["sh", "-c", "echo \"catalog ready\" > /data/index.html"]
        volumeMounts:
        - name: data
          mountPath: /data
      containers:
      - name: web
        image: nginx:1.25-alpine
        volumeMounts:
        - name: data
          mountPath: /usr/share/nginx/html
```

```bash
kubectl -n catalog rollout status deploy catalog
kubectl -n catalog exec deploy/catalog -c web -- wget -qO- http://localhost   # catalog ready
```

**Common trap:** a PVC with `local-path` stays `Pending` until a Pod uses it (`WaitForFirstConsumer`). That is normal; it turns `Bound` once the Deployment mounts it.
