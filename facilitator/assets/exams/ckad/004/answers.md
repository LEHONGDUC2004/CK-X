# CKAD-004 Real-Exam Simulation 4 — Answers

19 tasks, 100%, weighted like the CKAD curriculum: Design & Build 20, Deployment 20, Observability & Maintenance 15, Environment/Configuration/Security 25, Services & Networking 20. Pass mark of the real exam: 66%.

Every task names its server. Run `ssh <server>` first: each server has its own cluster.

---

## Question 1: CronJob with deadlines and a manual run (5%)

> Server: `ssh ckad9977`

```bash
kubectl apply -f - <<'YAML'
apiVersion: batch/v1
kind: CronJob
metadata: {name: cleanup, namespace: ops}
spec:
  schedule: "30 1 * * 1"
  concurrencyPolicy: Forbid
  startingDeadlineSeconds: 120
  successfulJobsHistoryLimit: 2
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      activeDeadlineSeconds: 60
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: cleanup
            image: busybox:1.36
            command: ["sh", "-c", "echo cleanup done"]
YAML
kubectl -n ops create job cleanup-now --from=cronjob/cleanup
kubectl -n ops wait --for=condition=complete job/cleanup-now --timeout=90s
```

**Common trap:** `concurrencyPolicy` left at the default `Allow`, or a Job created by hand instead of `kubectl create job --from=cronjob/cleanup`. `startingDeadlineSeconds` belongs to the CronJob spec, `activeDeadlineSeconds` to the Job template.

---

## Question 2: Init container and the Downward API (5%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: docs, namespace: docs}
spec:
  replicas: 2
  selector: {matchLabels: {app: docs}}
  template:
    metadata: {labels: {app: docs}}
    spec:
      volumes: [{name: html, emptyDir: {}}]
      initContainers:
      - name: render
        image: busybox:1.36
        env:
        - name: POD_NAME
          valueFrom: {fieldRef: {fieldPath: metadata.name}}
        command: ["sh", "-c", "echo \"served by $POD_NAME\" > /work/index.html"]
        volumeMounts: [{name: html, mountPath: /work}]
      containers:
      - name: web
        image: nginx:1.25-alpine
        volumeMounts: [{name: html, mountPath: /usr/share/nginx/html}]
YAML
kubectl -n docs rollout status deploy/docs --timeout=120s
```

**Common trap:** `echo served by $HOSTNAME` prints the same text, but the task asks for the Downward API (`fieldRef: metadata.name`). Read every requirement, not only the expected output.

---

## Question 3: One claim, a writer and a read-only reader (5%)

> Server: `ssh ckad9988`

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: shared-pvc, namespace: shared}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: standard
  resources: {requests: {storage: 100Mi}}
---
apiVersion: v1
kind: Pod
metadata: {name: writer, namespace: shared}
spec:
  volumes: [{name: data, persistentVolumeClaim: {claimName: shared-pvc}}]
  containers:
  - name: writer
    image: busybox:1.36
    command: ["sh", "-c", "while true; do date >> /data/log.txt; sleep 5; done"]
    volumeMounts: [{name: data, mountPath: /data}]
---
apiVersion: v1
kind: Pod
metadata: {name: reader, namespace: shared}
spec:
  volumes: [{name: data, persistentVolumeClaim: {claimName: shared-pvc}}]
  containers:
  - name: reader
    image: busybox:1.36
    command: ["tail", "-f", "/in/log.txt"]
    volumeMounts: [{name: data, mountPath: /in, readOnly: true}]
YAML
kubectl -n shared wait --for=condition=Ready pod/writer pod/reader --timeout=120s
```

**Common trap:** forgetting `readOnly: true` on the reader's `volumeMount`. Both Pods share one node here, which is why `ReadWriteOnce` works.

---

## Question 4: Turn a Pod into a Deployment (5%)

> Server: `ssh ckad9977`

```bash
cat > /opt/course/4/deploy.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ledger-api
  namespace: fin
  labels:
    app: ledger-api
    tier: backend
spec:
  replicas: 3
  selector:
    matchLabels:
      app: ledger-api
      tier: backend
  template:
    metadata:
      labels:
        app: ledger-api
        tier: backend
    spec:
      containers:
      - name: api
        image: nginx:1.25-alpine
        ports:
        - name: http
          containerPort: 80
        env:
        - name: LEDGER_MODE
          value: strict
        - name: LEDGER_REGION
          value: eu-west
YAML
kubectl apply -f /opt/course/4/deploy.yaml
kubectl -n fin delete pod ledger-api --wait=false
kubectl -n fin rollout status deploy/ledger-api --timeout=120s
```

**Common trap:** leaving the old Pod running: it keeps the same labels, so the Service sends traffic to 4 Pods instead of the 3 managed ones. Fastest route: `kubectl create deployment --dry-run=client -o yaml`, then copy labels, env and port from the Pod.

---

## Question 5: Canary by replica count (6%)

> Server: `ssh ckad9999`

```bash
kubectl -n shop get deploy shop-v1 -o json \
  | jq '.metadata = {name: "shop-v2", namespace: "shop"} | del(.status) | .spec.replicas = 2
        | .spec.selector.matchLabels.version = "v2" | .spec.template.metadata.labels.version = "v2"
        | (.spec.template.spec.volumes[] | select(.configMap.name == "shop-v1-html") | .configMap.name) = "shop-v2-html"' \
  | kubectl apply -f -
kubectl -n shop scale deploy shop-v1 --replicas=8
kubectl -n shop rollout status deploy/shop-v2 --timeout=120s
kubectl -n shop rollout status deploy/shop-v1 --timeout=120s
```

**Common trap:** creating `shop-v2` with 2 replicas but leaving `shop-v1` at 10. Then v2 gets 2/12 (17%) of the endpoints, not 20% of 10. The `shop-v2` selector must include `version: v2`, or it fights with `shop-v1` over the same Pods.

---

## Question 6: helm upgrade --install, values precedence, failed release (5%)

> Server: `ssh ckad9988`

```bash
helm upgrade --install web course/webapp -n web-apps -f /opt/course/6/values.yaml --set replicaCount=2
helm get manifest web -n web-apps > /opt/course/6/manifest.yaml
helm uninstall old-cache -n web-apps
kubectl -n web-apps rollout status deploy/web-webapp --timeout=120s
```

**Common trap:** `--set` always wins over `-f`. Without it the release gets 4 replicas from the file, and editing the file is not allowed. `helm install web` fails because the release already exists: upgrade it, which also keeps its history.

---

## Question 7: Kustomize overlay with images, replicas and a secretGenerator (5%)

> Server: `ssh ckad9977`

```bash
mkdir -p /opt/course/7/overlays/prod
cat > /opt/course/7/overlays/prod/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: catalog-prod
resources:
- ../../base
images:
- name: nginx
  newTag: 1.26-alpine
replicas:
- name: catalog
  count: 3
secretGenerator:
- name: db-creds
  literals:
  - DB_USER=catalog
  - DB_PASSWORD=s3cr3t
patches:
- path: env-patch.yaml
YAML
cat > /opt/course/7/overlays/prod/env-patch.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: catalog
spec:
  template:
    spec:
      containers:
      - name: catalog
        env:
        - name: DB_USER
          valueFrom:
            secretKeyRef: {name: db-creds, key: DB_USER}
YAML
kubectl kustomize /opt/course/7/overlays/prod > /opt/course/7/prod.yaml
kubectl apply -k /opt/course/7/overlays/prod
kubectl -n catalog-prod rollout status deploy/catalog --timeout=120s
```

**Common trap:** writing `value: catalog` for `DB_USER`. The env must come from `secretKeyRef` with name `db-creds`, and Kustomize rewrites that name to the hashed one (`db-creds-<hash>`) for you.

---

## Question 8: Rolling update strategy (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n queue patch deploy queue -p '{"spec":{"minReadySeconds":5,"revisionHistoryLimit":3,"strategy":{"type":"RollingUpdate","rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'
kubectl -n queue set image deploy/queue queue=nginx:1.26-alpine
kubectl -n queue rollout status deploy/queue --timeout=180s
```

**Common trap:** forgetting `revisionHistoryLimit` (the default is 10). `minReadySeconds` sits at Deployment `spec`, not inside `strategy`.

---

## Question 9: Fix a liveness probe (5%)

> Server: `ssh ckad9988`

```bash
kubectl -n pinger patch deploy pinger --type=json -p '[
 {"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/port","value":80},
 {"op":"add","path":"/spec/template/spec/containers/0/readinessProbe","value":{"httpGet":{"path":"/","port":80},"periodSeconds":5}}]'
kubectl -n pinger rollout status deploy/pinger --timeout=120s
```

**Common trap:** events show `Liveness probe failed: ... connect: connection refused` on 8080, but nginx listens on 80. Readiness without `periodSeconds` defaults to 10s.

---

## Question 10: kubectl debug with an ephemeral container (5%)

> Server: `ssh ckad9977`

```bash
kubectl -n debugging debug vault-agent --image=busybox:1.36 --container=debugger --target=app -- sleep 3600
for i in $(seq 1 30); do kubectl -n debugging exec vault-agent -c debugger -- true 2>/dev/null && break; sleep 2; done
kubectl -n debugging exec vault-agent -c debugger -- ps -o pid,args | awk '$1==1 {$1=""; sub(/^ /,""); print}' > /opt/course/10/main-process.txt
cat /opt/course/10/main-process.txt
```

**Common trap:** without `--target=app` the debugger has its own process namespace, so `ps` shows only `sleep`. `--copy-to` creates a new Pod, which the task forbids.

---

## Question 11: Warning events and a broken image (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n stage get events --field-selector type=Warning --sort-by=.metadata.creationTimestamp > /opt/course/11/warnings.txt
cat /opt/course/11/warnings.txt
kubectl -n stage set image deploy/worker nginx=nginx:1.25-alpine
kubectl -n stage rollout status deploy/worker --timeout=120s
```

**Common trap:** plain `kubectl get events` also writes the `Normal` events. Filter with `--field-selector type=Warning`. Find the container name for `set image` with `kubectl get deploy worker -o yaml`: here it is `nginx`.

---

## Question 12: ConfigMap with subPath, Secret with envFrom (6%)

> Server: `ssh ckad9988`

```bash
kubectl -n gateway create configmap gateway-conf --from-file=default.conf=/opt/course/12/default.conf
kubectl -n gateway create secret generic gateway-env --from-env-file=/opt/course/12/app.env
kubectl -n gateway patch deploy gateway --type=strategic -p '{"spec":{"template":{"spec":{
  "volumes":[{"name":"conf","configMap":{"name":"gateway-conf"}}],
  "containers":[{"name":"nginx",
    "volumeMounts":[{"name":"conf","mountPath":"/etc/nginx/conf.d/default.conf","subPath":"default.conf"}],
    "envFrom":[{"secretRef":{"name":"gateway-env"}}]}]}}}}'
kubectl -n gateway rollout status deploy/gateway --timeout=120s
```

**Common trap:** `--from-file=app.env` creates one key named `app.env`, which is not a valid variable name, so the Pod gets no `APP_ENV`. Use `--from-env-file`.

---

## Question 13: ServiceAccount, Role and RoleBinding (5%)

> Server: `ssh ckad9977`

```bash
kubectl -n apps create serviceaccount deployer
kubectl -n apps create role deployer --verb=get,list,patch --resource=deployments
kubectl -n apps patch role deployer --type=json -p '[{"op":"add","path":"/rules/-","value":{"apiGroups":[""],"resources":["pods"],"verbs":["watch"]}}]'
kubectl -n apps create rolebinding deployer --role=deployer --serviceaccount=apps:deployer
kubectl -n apps set serviceaccount deploy/deployer deployer
kubectl -n apps rollout status deploy/deployer --timeout=120s
```

**Common trap:** `kubectl create role --verb=...` takes one verb list for all resources, so add the `watch pods` rule as a second rule. Check with `kubectl auth can-i delete deployments -n apps --as=system:serviceaccount:apps:deployer` (must say `no`).

---

## Question 14: ResourceQuota blocks a Deployment (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n heavy describe quota
kubectl -n heavy set resources deploy/heavy -c heavy --requests=cpu=150m,memory=128Mi --limits=cpu=300m,memory=256Mi
kubectl -n heavy rollout status deploy/heavy --timeout=180s
sleep 3
kubectl -n heavy describe resourcequota compute > /opt/course/14/quota.txt
```

**Common trap:** the reason is in the ReplicaSet events (`kubectl describe rs`), not in the Pods, because no Pod exists. Write the file only after the 3 Pods run, so the usage shows `450m`.

---

## Question 15: Custom resource from a CRD schema (5%)

> Server: `ssh ckad9988`

```bash
kubectl explain widget.spec
kubectl apply -f - <<'YAML'
apiVersion: shop.example.com/v1
kind: Widget
metadata: {name: blue-widget, namespace: widgets}
spec:
  color: blue
  sizeInches: 3
  ownerTeam: team-a
YAML
kubectl get crd widgets.shop.example.com -o jsonpath='{range .spec.names.shortNames[*]}{@}{"\n"}{end}' > /opt/course/15/shortnames.txt
cat /opt/course/15/shortnames.txt
```

**Common trap:** guessing field names (`size`, `owner`). `kubectl explain widget.spec` shows `sizeInches` and `ownerTeam`. A `jsonpath` of `{.spec.names.shortNames}` prints `["wdg","wid"]` on one line, not one name per line.

---

## Question 16: imagePullSecrets on a ServiceAccount (4%)

> Server: `ssh ckad9977`

```bash
kubectl -n private create secret docker-registry regcred --docker-server=registry.local:5000 --docker-username=puller --docker-password=p4ss-2026
kubectl -n private patch serviceaccount default -p '{"imagePullSecrets":[{"name":"regcred"}]}'
```

**Common trap:** adding the Secret to the ServiceAccount's `secrets` field instead of `imagePullSecrets`. Check with `kubectl run x --image=nginx --dry-run=server -o yaml -n private | grep -A1 imagePullSecrets`.

---

## Question 17: Default deny with explicit allows (7%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny, namespace: vault}
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: web-egress, namespace: vault}
spec:
  podSelector: {matchLabels: {app: web}}
  policyTypes: [Egress]
  egress:
  - to:
    - podSelector: {matchLabels: {app: db}}
    ports: [{protocol: TCP, port: 5432}]
  - ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: db-ingress, namespace: vault}
spec:
  podSelector: {matchLabels: {app: db}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector: {matchLabels: {app: web}}
    ports: [{protocol: TCP, port: 5432}]
YAML
sleep 5; kubectl -n vault exec web -- curl -s -m 5 http://db:5432/
```

**Common trap:** forgetting DNS egress. Then `curl http://db:5432` fails on name resolution even though the db rule is right. Egress on the web side and ingress on the db side are both needed under a default deny. A port rule without `to:` opens that port to every destination (only the DNS rule is written that way here), and `db` needs no egress rule at all.

---

## Question 18: Service without selector and ExternalName (6%)

> Server: `ssh ckad9988`

```bash
IP=$(kubectl -n legacy get pod legacy-db -o jsonpath='{.status.podIP}')
kubectl apply -f - <<YAML
apiVersion: v1
kind: Service
metadata: {name: legacy-db, namespace: legacy}
spec:
  ports: [{port: 5432, targetPort: 5432}]
---
apiVersion: v1
kind: Endpoints
metadata: {name: legacy-db, namespace: legacy}
subsets:
- addresses: [{ip: $IP}]
  ports: [{port: 5432}]
---
apiVersion: v1
kind: Service
metadata: {name: payments, namespace: legacy}
spec:
  type: ExternalName
  externalName: payments.ext.svc.cluster.local
YAML
```

Also accepted: an EndpointSlice with label `kubernetes.io/service-name: legacy-db` instead of the Endpoints object.

**Common trap:** naming the Service port (`name: pg`) but leaving the Endpoints port unnamed. The names must match, or the Service has no backend. The Endpoints object must have the same name as the Service.

---

## Question 19: Service targetPort, Ingress with a named port (7%)

> Server: `ssh ckad9977`

```bash
kubectl -n blog patch svc blog-api --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":8080}]'
kubectl -n blog delete ingress blog-old
kubectl apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: blog, namespace: blog}
spec:
  ingressClassName: nginx
  rules:
  - host: blog.local
    http:
      paths:
      - {path: /, pathType: Prefix, backend: {service: {name: blog, port: {name: http}}}}
      - {path: /api, pathType: Prefix, backend: {service: {name: blog-api, port: {number: 8080}}}}
YAML
```

**Common trap:** writing `port: {number: 80}` for `blog` when the task asks for the port name (`port: {name: http}`). Leave `blog-old` in place and it competes for the same host and path.
