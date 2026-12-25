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
kubectl create cronjob report -n cron --image=busybox:1.36 --schedule='0 4 * * *' \
  --dry-run=client -o yaml -- sh -c 'echo report generated at $(date)' > /opt/course/2/cronjob.yaml
vi /opt/course/2/cronjob.yaml
```

Add the fields (container name must stay `report`):

```yaml
spec:
  schedule: "0 4 * * *"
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

The container (name, image, command) must stay the one in `job.yaml`, and `report-manual` must be created with `--from=cronjob/report`.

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
  storageClassName: standard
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

**Common trap:** a PVC with `standard` stays `Pending` until a Pod uses it (`WaitForFirstConsumer`). That is normal; it turns `Bound` once the Deployment mounts it.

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

Percentages with the same effect on 3 replicas are accepted (`maxSurge` 1-33% rounds up to 1, `maxUnavailable` up to 33% rounds down to 0). The Deployment starts with 50%/50%, and `rollout undo` does not change the strategy.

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

Keep `--sort-by=memory`: the file must list the highest memory first.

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

`scaleTargetRef.apiVersion` in `hpa.yaml` needs `apps/v1` too (the first `sed` covers it).

**Common trap:** changing only `apiVersion`. `apps/v1` rejects a Deployment without `spec.selector`; read the error and add it.

---

## Question 12: ConfigMap and Secret (6%)

> Server: `ssh ckad9999`

```bash
kubectl -n billing create configmap billing-config --from-file=/opt/course/12/app.properties
kubectl -n billing create secret generic billing-db --from-literal=DB_USER=billing --from-literal=DB_PASS=b1ll1ng-s3cret
kubectl -n billing edit deploy billing
```

```yaml
    spec:
      volumes:
      - name: db
        secret:
          secretName: billing-db
      - name: config
        configMap:
          name: billing-config
      containers:
      - name: app
        image: nginx:1.25-alpine
        env:
        - name: DB_PASS
          valueFrom:
            secretKeyRef:
              name: billing-db
              key: DB_PASS
        volumeMounts:
        - name: db
          mountPath: /etc/db
        - name: config
          mountPath: /etc/app
```

```bash
kubectl -n billing rollout status deploy billing
kubectl -n billing exec deploy/billing -- sh -c 'cat /etc/app/app.properties; cat /etc/db/DB_USER; echo; printenv DB_PASS'
```

`envFrom: [{secretRef: {name: billing-db}}]` is accepted for the variable too.

**Common trap:** `--from-env-file` instead of `--from-file`. It creates one key per line (`currency`, `retry.max`…) instead of the single key `app.properties`.

---

## Question 13: securityContext and Pod Security Admission (6%)

> Server: `ssh ckad9977`

```bash
kubectl label ns vault pod-security.kubernetes.io/enforce=restricted pod-security.kubernetes.io/enforce-version=latest
kubectl -n vault edit deploy vault-agent
```

```yaml
    spec:
      securityContext:
        seccompProfile:
          type: RuntimeDefault      # required by "restricted", although the task does not list it
      containers:
      - name: agent
        image: busybox:1.36
        command: ["sleep", "1d"]
        securityContext:
          runAsUser: 1000
          runAsNonRoot: true
          allowPrivilegeEscalation: false
          readOnlyRootFilesystem: true
          capabilities:
            drop: ["ALL"]
```

```bash
kubectl -n vault rollout status deploy vault-agent
kubectl -n vault exec deploy/vault-agent -- id -u    # 1000
# changing the version re-checks existing Pods: no warning = every Pod meets "restricted"
kubectl label ns vault pod-security.kubernetes.io/enforce=restricted pod-security.kubernetes.io/enforce-version=v1.37 --overwrite --dry-run=server
```

`runAsUser`, `runAsNonRoot` and `seccompProfile` may also sit at Pod or container level.

**Common traps:**
- forgetting `seccompProfile`. Items 1–4 are not enough for `restricted`: the ReplicaSet gets `FailedCreate ... violates PodSecurity "restricted:latest": seccompProfile`, and `kubectl get deploy` shows `0/1` up to date. See it with `kubectl -n vault describe rs` or `kubectl -n vault get events`.
- labelling the namespace and thinking you are done: the label does not touch running Pods, it only warns. The old root Pod keeps running until the new one replaces it.
- using `warn` or `audit` instead of `enforce`.
- putting `allowPrivilegeEscalation`, `capabilities` or `readOnlyRootFilesystem` in the Pod-level `securityContext`. They exist only on containers.

---

## Question 14: ServiceAccount and RBAC (6%)

> Server: `ssh ckad9988`

```bash
kubectl -n reports logs deploy/reporter --tail=2       # pods is forbidden ... reports:default
kubectl -n reports create sa reporter
kubectl -n reports create role pod-reader --verb=get,list,watch --resource=pods
kubectl -n reports create rolebinding reporter-pod-reader --role=pod-reader --serviceaccount=reports:reporter
kubectl -n reports set serviceaccount deploy reporter reporter
kubectl -n reports rollout status deploy reporter
kubectl -n reports logs deploy/reporter --tail=2       # "kind": "PodList"
kubectl auth can-i list pods -n reports --as=system:serviceaccount:reports:reporter > /opt/course/14/can-i.txt
```

**Common trap:** binding a broad ClusterRole such as `edit` to make the error go away. The task asks for exactly `get`, `list`, `watch` on pods; check with `kubectl auth can-i delete pods ... --as=...` (must be `no`).

---

## Question 15: ResourceQuota and LimitRange (4%)

> Server: `ssh ckad9977`

```bash
kubectl -n quota get deploy,rs,pods
kubectl -n quota describe rs -l app=batch | grep -i forbidden    # maximum cpu usage per Container is 500m
kubectl -n quota describe limitrange,resourcequota
kubectl -n quota set resources deploy batch -c worker \
  --requests=cpu=100m,memory=128Mi --limits=cpu=250m,memory=256Mi
kubectl -n quota rollout status deploy batch
```

**Common trap:** looking only at the Pods. When admission rejects them, no Pod exists; the reason is in the ReplicaSet's events.

---

## Question 16: Custom resource (3%)

> Server: `ssh ckad9999`

```bash
kubectl get crd backups.stable.example.com -o yaml | less    # group, version, kind, schema
kubectl explain backup.spec
```

```yaml
apiVersion: stable.example.com/v1
kind: Backup
metadata:
  name: nightly
  namespace: ops
spec:
  schedule: "0 2 * * *"
  retentionDays: 7
  target: billing-db
```

```bash
kubectl apply -f backup.yaml
kubectl api-resources | grep backups      # SHORTNAMES column: bkp
echo bkp > /opt/course/16/shortname.txt
```

**Common trap:** `retentionDays: "7"` (a string). The schema says integer and the API rejects it.

---

## Question 17: NetworkPolicy (7%)

> Server: `ssh ckad9988`

```bash
kubectl -n netpol get pods --show-labels
kubectl -n netpol get networkpolicy
```

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: api-policy
  namespace: netpol
spec:
  podSelector:
    matchLabels:
      app: api
  policyTypes: [Ingress, Egress]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: frontend
    ports:
    - protocol: TCP
      port: 8080
  egress:
  - to:
    - podSelector:
        matchLabels:
          app: db
    ports:
    - protocol: TCP
      port: 5432
  - ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
```

```bash
kubectl apply -f api-policy.yaml
kubectl -n netpol exec frontend -- wget -qO- -T 3 http://api:8080      # api-ok
kubectl -n netpol exec api -- nc -z -w 3 db 5432 && echo db-ok
```

**Common traps:** a second dash (`- podSelector` under `from`/`to`) turns one condition into two (OR), and `to`/`ports` written as two rules allows port 5432 to anywhere. Also forgetting the DNS rule. With egress restricted, `api` can no longer resolve `db` by name even though port 5432 is allowed.

---

## Question 18: Fix a Service and add a NodePort (6%)

> Server: `ssh ckad9977`

```bash
kubectl -n store get pods --show-labels                 # app=store,tier=web
kubectl -n store get endpointslices                     # store has no endpoints
kubectl -n store edit svc store                         # selector app: store, targetPort: 80
kubectl -n store expose deploy store --name=store-np --type=NodePort --port=80
kubectl -n store edit svc store-np                      # nodePort: 30080
kubectl -n store get endpointslices                     # 2 endpoints on port 80
kubectl run tmp --rm -it --restart=Never --image=busybox:1.36 -- wget -qO- http://store.store
```

**Common trap:** fixing only the selector. The endpoints then appear, but on port 8080 where nothing listens; check the `PORTS` column of the EndpointSlice.

---

## Question 19: Ingress (7%)

> Server: `ssh ckad9999`

```bash
kubectl -n shop create ingress shop --class=nginx \
  --rule='shop.local/api*=api:8080' --rule='shop.local/*=web:80'
kubectl -n shop describe ingress shop
kubectl run tmp --rm -it --restart=Never --image=curlimages/curl:8.11.0 -- \
  curl -s -H 'Host: shop.local' http://ingress-nginx-controller.ingress-nginx/api/orders      # api-ok
```

A trailing `*` in `--rule` creates `pathType: Prefix`; without it the path type is `Exact`.

**Common trap:** `--rule='shop.local/api=api:8080'` (no `*`) makes `/api` Exact, so `/api/orders` falls through to `web`.
