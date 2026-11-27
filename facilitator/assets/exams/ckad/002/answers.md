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

---

## Question 5: Rollback and rollout strategy (6%)

> Server: `ssh ckad9988`

```bash
kubectl -n api rollout history deploy api
kubectl -n api rollout history deploy api --revision=1 | grep Image   # nginx:1.25-alpine
kubectl -n api rollout undo deploy api --to-revision=1
kubectl -n api patch deploy api -p '{"spec":{"strategy":{"type":"RollingUpdate","rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'
kubectl -n api rollout status deploy api
```

**Common trap:** `kubectl rollout undo` without `--to-revision` goes back one revision only, to `nginx:1.26-alpine`. Check the image of each revision first.

---

## Question 6: Canary Deployment (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n canary get svc web -o jsonpath='{.spec.selector}'   # {"app":"web"}
kubectl -n canary get deploy web-v1 -o yaml > web-v2.yaml
vi web-v2.yaml   # name web-v2, replicas 1, labels app=web + version=v2 (selector and template), image nginx:1.26-alpine
kubectl apply -f web-v2.yaml
kubectl -n canary get endpointslices -l kubernetes.io/service-name=web   # 5 endpoints
```

Remove `resourceVersion`, `uid` and `status` from the copied YAML before applying.

**Common trap:** giving the new Pods the label `app: web-v2`. They must carry the label the Service selects (`app: web`), plus something that keeps the two Deployments' selectors apart (`version: v2`).

---

## Question 7: Helm operations (5%)

> Server: `ssh ckad9977`

```bash
helm ls -n helm-apps -a              # -a also shows pending/failed releases
helm uninstall internal-v1 -n helm-apps
helm repo update
helm search repo course/shop --versions
helm upgrade shop course/shop --version 0.2.0 -n helm-apps
helm install blog course/blog --set replicaCount=2 -n helm-apps
helm uninstall legacy-api -n helm-apps
kubectl -n helm-apps get deploy blog
```

**Common trap:** plain `helm ls` hides releases in `pending-install`. Use `helm ls -a` (or `--pending`) to find them.

---

## Question 8: Kustomize overlay (4%)

> Server: `ssh ckad9988`

```yaml
# /opt/course/8/overlays/prod/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: inv-prod
resources:
- ../../base
images:
- name: nginx
  newTag: 1.26-alpine
labels:
- pairs:
    env: prod
replicas:
- name: inventory
  count: 3
```

```bash
kubectl kustomize /opt/course/8/overlays/prod     # review the output first
kubectl apply -k /opt/course/8/overlays/prod
kubectl -n inv-prod get deploy,svc --show-labels
```

`commonLabels` or a replicas patch are accepted as well.

**Common trap:** editing the files in `base`. The base is shared by every environment; production changes belong in the overlay.

---

## Question 9: Readiness and liveness probes (5%)

> Server: `ssh ckad9977`

```bash
kubectl -n checkout describe pod -l app=checkout | grep -A3 Readiness   # probe hits :8080/healthz
kubectl -n checkout edit deploy checkout
```

```yaml
      containers:
      - name: web
        readinessProbe:
          httpGet:
            path: /
            port: 80
          periodSeconds: 5
        livenessProbe:
          tcpSocket:
            port: 80
          initialDelaySeconds: 10
          periodSeconds: 15
```

```bash
kubectl -n checkout rollout status deploy checkout
```

The named port `http` works too.

**Common trap:** writing the liveness probe as `httpGet`. The task asks for a TCP check: `tcpSocket`.

---

## Question 10: Debug a failing Pod (7%)

> Server: `ssh ckad9999`

```bash
kubectl -n kitchen get pods                       # oven: CrashLoopBackOff
echo oven > /opt/course/10/pod.txt
kubectl -n kitchen logs oven --previous           # ERROR: /etc/oven/temperature not found
kubectl -n kitchen logs oven --previous > /opt/course/10/error.txt
kubectl top pod -n kitchen --sort-by=memory > /opt/course/10/top.txt
kubectl -n kitchen get cm oven-config -o yaml     # key is misspelled: temprature
kubectl -n kitchen edit cm oven-config            # rename the key to temperature
kubectl -n kitchen get pod oven -o yaml > oven.yaml
kubectl replace --force -f oven.yaml              # restart now instead of waiting for the back-off
kubectl -n kitchen get pod oven                   # Running
```

Mapping the key in the Pod's volume (`items: [{key: temprature, path: temperature}]`) is accepted too.

**Common trap:** "fixing" the Pod by changing its command. The task forbids it, and it hides the real fault (the ConfigMap).

---

## Question 11: Removed API versions (3%)

> Server: `ssh ckad9988`

```bash
cd /opt/course/11
kubectl explain deployment | head -3     # apps/v1
kubectl explain hpa | head -3            # autoscaling/v2
sed -i 's#apps/v1beta1#apps/v1#' deploy.yaml hpa.yaml
sed -i 's#autoscaling/v2beta2#autoscaling/v2#' hpa.yaml
vi deploy.yaml                           # apps/v1 requires spec.selector
```

```yaml
spec:
  replicas: 1
  selector:
    matchLabels:
      app: ledger
```

```bash
kubectl apply -f deploy.yaml -f hpa.yaml
kubectl -n ledger get deploy,hpa
```

**Common trap:** changing only `apiVersion`. `apps/v1` rejects a Deployment without `spec.selector`; read the error and add it.
