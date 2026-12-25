# CKAD-006 Real-Exam Simulation 6 — Answers

20 tasks, 100%, harder than the real exam: 15 tasks of 4% and 5 multi-fault troubleshooting tasks of 8% (40%). Every fault of a troubleshooting task is graded on its own, so a partial fix earns partial points. Pass mark of the real exam: 66%.

Every task names its server. Run `ssh <server>` first: each server has its own cluster.

---

## Question 1: CronJob with a time zone (4%)

> Server: `ssh ckad9977`

```bash
kubectl apply -f - <<'YAML'
apiVersion: batch/v1
kind: CronJob
metadata: {name: rotate, namespace: rotate}
spec:
  schedule: "15 2 * * *"
  timeZone: Asia/Ho_Chi_Minh
  concurrencyPolicy: Replace
  jobTemplate:
    spec:
      completions: 4
      parallelism: 2
      backoffLimit: 2
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: rotate
            image: busybox:1.36
            command: ["sh", "-c", "echo rotated"]
YAML
kubectl -n rotate create job rotate-now --from=cronjob/rotate
kubectl -n rotate wait --for=condition=complete job/rotate-now --timeout=120s
```

**Common trap:** the time zone goes into `spec.timeZone`, not into the schedule string (`CRON_TZ=` prefixes are rejected). `concurrencyPolicy: Replace` stops the old run.

---

## Question 2: Init containers in order and a memory volume (4%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: migrator, namespace: migrate}
spec:
  replicas: 1
  selector: {matchLabels: {app: migrator}}
  template:
    metadata: {labels: {app: migrator}}
    spec:
      volumes:
      - name: work
        emptyDir: {medium: Memory, sizeLimit: 16Mi}
      - name: schema
        configMap: {name: schema}
      initContainers:
      - name: wait-db
        image: busybox:1.36
        command: ["sh", "-c", "until nslookup db.migrate.svc.cluster.local; do sleep 2; done"]
      - name: migrate
        image: busybox:1.36
        command: ["sh", "-c", "cp /schema/schema.sql /work/"]
        volumeMounts: [{name: work, mountPath: /work}, {name: schema, mountPath: /schema}]
      containers:
      - name: web
        image: nginx:1.25-alpine
        volumeMounts: [{name: work, mountPath: /usr/share/nginx/html}]
YAML
kubectl -n migrate rollout status deploy/migrator --timeout=120s
```

**Common trap:** an `emptyDir` lives in memory only with `medium: Memory`. `sizeLimit` alone limits a disk-backed volume. `wait-db` must really wait for the name (`until nslookup db...`).

---

## Question 3: Bind a claim to a labeled PV (4%)

> Server: `ssh ckad9988`

```bash
kubectl get pv --show-labels
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: fast-claim, namespace: fastdata}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: manual
  resources: {requests: {storage: 100Mi}}
  selector:
    matchLabels: {tier: fast}
---
apiVersion: v1
kind: Pod
metadata: {name: writer, namespace: fastdata}
spec:
  volumes: [{name: data, persistentVolumeClaim: {claimName: fast-claim}}]
  containers:
  - name: writer
    image: busybox:1.36
    command: ["sh", "-c", "echo fast-ok > /data/check.txt; exec sleep 86400"]
    volumeMounts: [{name: data, mountPath: /data}]
YAML
kubectl -n fastdata wait --for=condition=Ready pod/writer --timeout=90s
```

**Common trap:** without `selector.matchLabels: {tier: fast}` the binder picks the smallest PV that fits, which is `pv-slow` (150Mi).

---

## Question 4: Indexed Job (4%)

> Server: `ssh ckad9977`

```bash
kubectl apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata: {name: shards, namespace: shards}
spec:
  completionMode: Indexed
  completions: 3
  parallelism: 3
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: shard
        image: busybox:1.36
        command: ["sh", "-c", "echo shard $JOB_COMPLETION_INDEX"]
YAML
kubectl -n shards wait --for=condition=complete job/shards --timeout=120s
for p in $(kubectl -n shards get pods -l job-name=shards -o name); do kubectl -n shards logs $p; done | sort > /opt/course/4/shards.txt
cat /opt/course/4/shards.txt
```

**Common trap:** `kubectl logs job/shards` shows only one Pod. Loop over the Pods (`-l job-name=shards`) and sort. The index is in `$JOB_COMPLETION_INDEX`.

---

## Question 5: Kustomize: merge a generated ConfigMap, remove an env (4%)

> Server: `ssh ckad9999`

```bash
mkdir -p /opt/course/5/overlays/prod
cat > /opt/course/5/overlays/prod/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: web-prod
nameSuffix: -prod
resources:
- ../../base
configMapGenerator:
- name: web-config
  behavior: merge
  literals:
  - LOG_LEVEL=warn
  - CACHE=on
patches:
- target: {kind: Deployment, name: web}
  patch: |-
    - op: remove
      path: /spec/template/spec/containers/0/env/0
YAML
kubectl apply -k /opt/course/5/overlays/prod
kubectl -n web-prod rollout status deploy/web-prod --timeout=120s
```

Also accepted: a strategic merge patch with `$patch: delete` for the env entry.

**Common trap:** an overlay `configMapGenerator` for a name from the base needs `behavior: merge`, otherwise the build fails. Removing the env must keep `TEAM`. The overlay must be in `/opt/course/5/overlays/prod`: a live edit is not enough.

---

## Question 6: Pull a chart, add a template, install locally (4%)

> Server: `ssh ckad9988`

```bash
helm pull course/webapp --version 0.1.0 --untar --untardir /opt/course/6
cat > /opt/course/6/webapp/templates/banner.yaml <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-banner
data:
  banner: {{ .Values.banner | quote }}
YAML
echo 'banner: welcome' >> /opt/course/6/webapp/values.yaml
helm install promo /opt/course/6/webapp -n promo --set banner="Black Friday"
```

**Common trap:** the default value belongs in the chart's `values.yaml`. Quote the value in the template (`| quote`), or `Black Friday` breaks the YAML.

---

## Question 7: HPA with a scale-down window (4%)

> Server: `ssh ckad9977`

```bash
kubectl -n autoscale set resources deploy/web --requests=cpu=50m
kubectl -n autoscale rollout status deploy/web --timeout=120s
kubectl apply -f - <<'YAML'
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: {name: web, namespace: autoscale}
spec:
  scaleTargetRef: {apiVersion: apps/v1, kind: Deployment, name: web}
  minReplicas: 2
  maxReplicas: 6
  metrics:
  - type: Resource
    resource:
      name: cpu
      target: {type: Utilization, averageUtilization: 60}
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 60
YAML
```

**Common trap:** CPU utilization is a percentage of the CPU request. Without a request the HPA shows `<unknown>` for ever.

---

## Question 8: Startup, liveness and readiness probes (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n probes6 patch deploy api --type=strategic -p '{"spec":{"template":{"spec":{"containers":[{"name":"api",
  "startupProbe":{"tcpSocket":{"port":"http"},"periodSeconds":2,"failureThreshold":30},
  "livenessProbe":{"httpGet":{"path":"/healthz","port":"http"},"periodSeconds":10},
  "readinessProbe":{"exec":{"command":["test","-f","/tmp/ready"]}}}]}}}}'
kubectl -n probes6 rollout status deploy/api --timeout=180s
```

**Common trap:** `failureThreshold × periodSeconds` is the startup budget: 30 × 2s = 60s. The readiness probe must be `exec`, not `httpGet`.

---

## Question 9: Removed API versions (4%)

> Server: `ssh ckad9988`

```bash
sed -i 's#^apiVersion: batch/v1beta1#apiVersion: batch/v1#' /opt/course/9/cronjob.yaml
python3 - <<'PY'
p = "/opt/course/9/hpa.yaml"
s = open(p).read()
s = s.replace("apiVersion: autoscaling/v2beta1", "apiVersion: autoscaling/v2")
s = s.replace("      targetAverageUtilization: 70", "      target:\n        type: Utilization\n        averageUtilization: 70")
open(p, "w").write(s)
PY
kubectl apply -f /opt/course/9/cronjob.yaml -f /opt/course/9/hpa.yaml
```

**Common trap:** `autoscaling/v2` does not know `targetAverageUtilization`. It became `target: {type: Utilization, averageUtilization: 70}`. Changing only the apiVersion is rejected.

---

## Question 10: OOMKilled (4%)

> Server: `ssh ckad9977`

```bash
for i in $(seq 1 30); do
  r=$(kubectl -n oom get pods -l app=cache-warm -o jsonpath='{.items[0].status.containerStatuses[0].lastState.terminated.reason}')
  [ -n "$r" ] && break; sleep 2
done
echo "$r" > /opt/course/10/reason.txt
kubectl -n oom set resources deploy/cache-warm --limits=memory=128Mi
kubectl -n oom rollout status deploy/cache-warm --timeout=120s
```

**Common trap:** `CrashLoopBackOff` is the waiting state, not the termination reason. The reason is in `lastState.terminated.reason`: `OOMKilled`. Raise only the memory limit: changing the command, image or requests scores nothing for the fix.

---

## Question 11: Write a CRD with validation and columns (4%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: backups.ops.example.com}
spec:
  group: ops.example.com
  scope: Namespaced
  names: {kind: Backup, plural: backups, singular: backup, shortNames: [bk]}
  versions:
  - name: v1
    served: true
    storage: true
    additionalPrinterColumns:
    - {name: Schedule, type: string, jsonPath: .spec.schedule}
    - {name: Retention, type: integer, jsonPath: .spec.retentionDays}
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required: [schedule]
            properties:
              schedule: {type: string}
              retentionDays: {type: integer, minimum: 1, maximum: 30}
YAML
kubectl wait --for=condition=Established crd/backups.ops.example.com --timeout=30s
kubectl apply -f - <<'YAML'
apiVersion: ops.example.com/v1
kind: Backup
metadata: {name: daily, namespace: backups6}
spec: {schedule: "0 3 * * *", retentionDays: 7}
YAML
kubectl -n backups6 get bk
```

**Common trap:** required fields go in the `required` list of the parent object. Printer columns belong to each version (`additionalPrinterColumns`).

---

## Question 12: ConfigMap from a directory and an optional key (4%)

> Server: `ssh ckad9988`

```bash
kubectl -n appcfg create configmap app-files --from-file=/opt/course/12/conf/
kubectl -n appcfg patch deploy app --type=strategic -p '{"spec":{"template":{"spec":{
  "volumes":[{"name":"files","configMap":{"name":"app-files"}}],
  "containers":[{"name":"app",
    "volumeMounts":[{"name":"files","mountPath":"/etc/app"}],
    "env":[{"name":"FEATURE_X","valueFrom":{"configMapKeyRef":{"name":"feature-flags","key":"FEATURE_X","optional":true}}}]}]}}}}'
kubectl -n appcfg rollout status deploy/app --timeout=120s
```

**Common trap:** a `configMapKeyRef` to a missing ConfigMap blocks the Pod (`CreateContainerConfigError`) unless it has `optional: true`.

---

## Question 13: Groups and seccomp (4%)

> Server: `ssh ckad9977`

```bash
kubectl -n groups patch deploy shared --type=strategic -p '{"spec":{"template":{"spec":{"securityContext":{
  "runAsUser":1000,"runAsGroup":3000,"fsGroup":2000,"fsGroupChangePolicy":"OnRootMismatch",
  "supplementalGroups":[4000],"seccompProfile":{"type":"RuntimeDefault"}}}}}}'
kubectl -n groups rollout status deploy/shared --timeout=120s
kubectl -n groups exec deploy/shared -c app -- id > /opt/course/13/id.txt
cat /opt/course/13/id.txt
```

**Common trap:** `fsGroupChangePolicy` and `supplementalGroups` exist only in the Pod `securityContext`. `seccompProfile: {type: RuntimeDefault}` can be set at either level.

---

## Question 14: RBAC and a time-limited token (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n ci create role ci-bot --verb=get,list,update --resource=deployments
kubectl -n ci create rolebinding ci-bot --role=ci-bot --serviceaccount=ci:ci-bot
kubectl -n ci create token ci-bot --duration=2h > /opt/course/14/token
```

**Common trap:** `kubectl create token --duration=2h` makes a 7200s token. Grant only get, list and update on deployments (`patch` is a separate verb).

---

## Question 15: Object-count quota (4%)

> Server: `ssh ckad9988`

```bash
kubectl -n sandbox create quota objects --hard=pods=2,count/configmaps=3,services.nodeports=0
kubectl -n sandbox create service nodeport web --tcp=80:80 2> /opt/course/15/nodeport-error.txt
cat /opt/course/15/nodeport-error.txt
```

**Common trap:** the quota key for NodePorts is `services.nodeports`. kubectl writes the error to stderr, so redirect `2>` into the file.

---

## Question 16: TLS Ingress that serves the wrong certificate (8%)

> Server: `ssh ckad9977`

Faults to find: Secret `shop-tls` is `Opaque` with keys `cert`/`key` (it must be `kubernetes.io/tls` with `tls.crt`/`tls.key`); the Ingress refers to Secret `shop-tls-cert`; the backend uses port name `https`, but the Service port is named `http`.

```bash
kubectl -n secure16 delete secret shop-tls
kubectl -n secure16 create secret tls shop-tls --cert=/opt/course/16/tls.crt --key=/opt/course/16/tls.key
kubectl -n secure16 patch ingress shop --type=json -p '[
 {"op":"replace","path":"/spec/tls/0/secretName","value":"shop-tls"},
 {"op":"replace","path":"/spec/rules/0/http/paths/0/backend/service/port","value":{"name":"http"}}]'
```

**Common trap:** the type of a Secret cannot be changed. Delete it and recreate it with `kubectl create secret tls`. ingress-nginx serves its default certificate as long as the Secret is wrong.

---

## Question 17: Kustomize overlay with silent faults (8%)

> Server: `ssh ckad9999`

Faults to find: `replicas` names `ledger-app` (the Deployment is `ledger`); `images` uses `nginx:1.25-alpine` as the name (it must be `nginx`); `configMapGenerator` uses `envs`, which creates one key per line, instead of `files`.

```bash
kubectl kustomize /opt/course/17/overlays/prod | grep -E 'replicas|image|app.properties|db.pool'
cat > /opt/course/17/overlays/prod/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: ledger-prod
resources:
- ../../base
replicas:
- name: ledger
  count: 3
images:
- name: nginx
  newTag: 1.26-alpine
configMapGenerator:
- name: ledger-config
  files:
  - app.properties
YAML
kubectl apply -k /opt/course/17/overlays/prod
kubectl -n ledger-prod rollout status deploy/ledger --timeout=120s
```

**Common trap:** Kustomize ignores entries that match nothing, so the build succeeds. Compare `kubectl kustomize` output with what you expect.

---

## Question 18: NetworkPolicy ports, AND rules and DNS (8%)

> Server: `ssh ckad9988`

Faults to find: `ui-egress` allows port 80 (the Service port) instead of the Pod port 8080; `store-ingress` requires `role: ui`, but the Pod has `app: ui`; the DNS rule of `ui-egress` selects namespaces with label `name: kube-system`, which no namespace has (use `kubernetes.io/metadata.name`).

```bash
kubectl -n web18 patch networkpolicy ui-egress --type=json -p '[
 {"op":"replace","path":"/spec/egress/0/ports/0/port","value":8080},
 {"op":"replace","path":"/spec/egress/1/to/0/namespaceSelector/matchLabels","value":{"kubernetes.io/metadata.name":"kube-system"}}]'
kubectl -n data18 patch networkpolicy store-ingress --type=json -p '[{"op":"replace","path":"/spec/ingress/0/from/0/podSelector/matchLabels","value":{"app":"ui"}}]'
sleep 5; kubectl -n web18 exec ui -- curl -s -m 5 http://store.data18
```

Also accepted: a DNS rule with only the ports 53 and no `to`, and a store rule without `ports`. A wider rule (`namespaceSelector: {}`, or a `from` entry without the Pod label) loses the marks of that policy.

**Common trap:** NetworkPolicies see Pod ports after the Service translation, so allow 8080, not 80. Inside one `from` element, `namespaceSelector` and `podSelector` must both match. Every namespace has the label `kubernetes.io/metadata.name`; other labels exist only if someone set them.

---

## Question 19: StatefulSet that never starts (8%)

> Server: `ssh ckad9977`

Faults to find: `serviceName: kv-headless` (the headless Service is `kv`); `volumeClaimTemplates` use StorageClass `fast`, which does not exist; the readiness probe checks port 6380.

```bash
kubectl -n kv get sts kv -o json | jq 'del(.status) | del(.metadata.uid, .metadata.resourceVersion, .metadata.creationTimestamp, .metadata.generation, .metadata.managedFields)
  | .spec.serviceName="kv" | .spec.volumeClaimTemplates[0].spec.storageClassName="standard"
  | .spec.template.spec.containers[0].readinessProbe.tcpSocket.port=6379' > /tmp/kv.json
kubectl -n kv delete sts kv --wait=true
kubectl -n kv delete pvc -l app=kv --ignore-not-found --wait=true
kubectl -n kv delete pvc data-kv-0 data-kv-1 data-kv-2 --ignore-not-found --wait=true
kubectl apply -f /tmp/kv.json
kubectl -n kv rollout status sts/kv --timeout=180s
```

**Common trap:** `serviceName` and `volumeClaimTemplates` cannot be changed. Delete the StatefulSet and its PVCs, then recreate it. Creating a Service `kv-headless` gives other DNS names than the task asks for.

---

## Question 20: CronJob that never runs (8%)

> Server: `ssh ckad9999`

Faults to find: `suspend: true`; schedule `0 0 31 2 *` (31 February never comes); ServiceAccount `reporter` does not exist and needs a Role that allows listing Pods.

```bash
kubectl -n audit create serviceaccount reporter
kubectl -n audit create role pod-reader --verb=list --resource=pods
kubectl -n audit create rolebinding reporter --role=pod-reader --serviceaccount=audit:reporter
kubectl -n audit patch cronjob audit -p '{"spec":{"suspend":false,"schedule":"*/5 * * * *"}}'
kubectl -n audit create job audit-manual --from=cronjob/audit
kubectl -n audit wait --for=condition=complete job/audit-manual --timeout=90s
```

**Common trap:** a Job whose ServiceAccount does not exist never creates a Pod (`FailedCreate` event on the Job). The ServiceAccount alone is not enough: the Job gets HTTP 403 without the Role.
