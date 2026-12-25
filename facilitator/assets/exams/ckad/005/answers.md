# CKAD-005 Real-Exam Simulation 5 — Answers

20 tasks, 100%, harder than the real exam: 15 tasks of 4% and 5 multi-fault troubleshooting tasks of 8% (40%). Every fault of a troubleshooting task is graded on its own, so a partial fix earns partial points. Pass mark of the real exam: 66%.

Every task names its server. Run `ssh <server>` first: each server has its own cluster.

---

## Question 1: Multi-stage build and a read-only container (4%)

> Server: `ssh ckad9988`

```bash
cd /opt/course/1/site
sed -i 's/--from=builder/--from=build/' Dockerfile
docker build -t site:3.0 .
docker run -d --name site --read-only --tmpfs /var/cache/nginx --tmpfs /var/run -p 8081:80 site:3.0
sleep 2; curl -s localhost:8081
```

**Common trap:** `COPY --from=builder` names a stage that does not exist (the stage is `build`), so Docker tries to pull an image called `builder`. With `--read-only`, nginx needs writable `/var/cache/nginx` and `/var/run`: add `--tmpfs` for both, or the container exits.

---

## Question 2: Partitioned StatefulSet update (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n ledger patch sts ledger -p '{"spec":{"updateStrategy":{"type":"RollingUpdate","rollingUpdate":{"partition":2}}}}'
kubectl -n ledger set image sts/ledger nginx=nginx:1.26-alpine
kubectl -n ledger rollout status sts/ledger --timeout=120s
```

**Common trap:** the order matters. Set `partition: 2` first, then change the image. Changing the image first rolls all three Pods before the partition exists.

---

## Question 3: Native sidecar with a startup probe (4%)

> Server: `ssh ckad9977`

```bash
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: app, namespace: sidecar}
spec:
  replicas: 1
  selector:
    matchLabels: {app: app}
  template:
    metadata:
      labels: {app: app}
    spec:
      volumes:
      - name: www
        configMap: {name: proxy-www}
      initContainers:
      - name: proxy
        image: busybox:1.36
        restartPolicy: Always
        command: ["sh", "-c", "sleep 3; exec httpd -f -p 8080 -h /www"]
        volumeMounts: [{name: www, mountPath: /www}]
        startupProbe:
          tcpSocket: {port: 8080}
          periodSeconds: 1
          failureThreshold: 30
      containers:
      - name: main
        image: busybox:1.36
        command: ["sh", "-c", "wget -qO /tmp/config -T 2 http://127.0.0.1:8080/config || { echo 'proxy not reachable'; exit 1; }; echo \"loaded $(cat /tmp/config)\"; exec sleep 86400"]
YAML
kubectl -n sidecar rollout status deploy/app --timeout=120s
```

**Common trap:** a native sidecar (`initContainers` with `restartPolicy: Always`) alone is not enough. The next container starts as soon as the sidecar has started, not when it listens. A `startupProbe` on the sidecar makes `main` wait.

---

## Question 4: DaemonSet on a labeled node (4%)

> Server: `ssh ckad9999`

```bash
W=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
kubectl label node "$W" disk=ssd
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: DaemonSet
metadata: {name: node-probe, namespace: probes}
spec:
  selector:
    matchLabels: {app: node-probe}
  template:
    metadata:
      labels: {app: node-probe}
    spec:
      nodeSelector: {disk: ssd}
      containers:
      - name: probe
        image: busybox:1.36
        env:
        - name: NODE_NAME
          valueFrom: {fieldRef: {fieldPath: spec.nodeName}}
        command: ["sh", "-c", "echo \"probe on $NODE_NAME\"; exec sleep 86400"]
YAML
kubectl -n probes rollout status ds/node-probe --timeout=120s
```

**Common trap:** `fieldPath: metadata.name` gives the Pod name. The node name is `spec.nodeName`. Find the worker with `kubectl get nodes -l '!node-role.kubernetes.io/control-plane'`.

---

## Question 5: Roll back to the last working revision (4%)

> Server: `ssh ckad9988`

```bash
kubectl -n billing rollout history deploy/billing
kubectl -n billing rollout undo deploy/billing --to-revision=2
echo 2 > /opt/course/5/revision.txt
kubectl -n billing rollout status deploy/billing --timeout=120s
```

**Common trap:** plain `kubectl rollout undo` goes back one revision, to revision 3, whose image tag is broken. Read `kubectl rollout history` (and `--revision=N`) and use `--to-revision=2`.

---

## Question 6: Fix a broken Helm chart (4%)

> Server: `ssh ckad9977`

```bash
cd /opt/course/6/webapp
helm lint .                      # values.yaml: "tag" is indented one space too little
helm template t . | less         # renders, but the install still fails:
helm install color . -n colors --create-namespace --dry-run=server   # no matches for kind "Deployment" in version "apps/v1beta2"
```

Three faults in the chart:

| File | Fault | Fix |
|---|---|---|
| `values.yaml` | ` tag: ""` is not under `image:` | indent it two spaces, and set it to `"1.25-alpine"` |
| `templates/deployment.yaml` | `apiVersion: apps/v1beta2` was removed in v1.16 | `apiVersion: apps/v1` |
| `templates/deployment.yaml` | `replicas: {{ .Values.replicas }}`, but the value is called `replicaCount` | `replicas: {{ .Values.replicaCount }}` |

```yaml
# values.yaml
replicaCount: 3
image:
  repository: nginx
  tag: "1.25-alpine"
  pullPolicy: IfNotPresent
service:
  type: NodePort
  port: 80
```

```bash
sed -i 's/^appVersion: .*/appVersion: "1.20.0"/' Chart.yaml
sed -i -e 's#apps/v1beta2#apps/v1#' -e 's/\.Values\.replicas }}/.Values.replicaCount }}/' templates/deployment.yaml
helm install color . -n colors --create-namespace
helm list -n colors              # APP VERSION 1.20.0
kubectl -n colors get deploy,svc -o wide
```

**Common traps:**
- changing `appVersion` without setting `image.tag`: the template falls back to `.Chart.AppVersion`, so the Pods would run `nginx:1.20.0`.
- setting `replicaCount: 3` and not looking at the template: `{{ .Values.replicas }}` renders empty, and the Deployment runs 1 Pod.
- hard-coding `replicas: 3` or `type: NodePort` in a template: the settings must come from `values.yaml`.

---

## Question 7: Stuck rollout and progress deadline (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n rollout rollout history deploy/catalog
echo 2 > /opt/course/7/broken.txt
kubectl -n rollout rollout undo deploy/catalog
kubectl -n rollout patch deploy catalog -p '{"spec":{"progressDeadlineSeconds":60}}'
kubectl -n rollout rollout status deploy/catalog --timeout=120s
```

**Common trap:** the broken revision is the one shown before the undo (2). After `rollout undo` the working template becomes revision 3.

---

## Question 8: Liveness probe timeout (4%)

> Server: `ssh ckad9988`

```bash
kubectl -n slowapi describe pod -l app=slowapi | grep -i liveness
kubectl -n slowapi patch deploy slowapi --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/timeoutSeconds","value":5}]'
kubectl -n slowapi rollout status deploy/slowapi --timeout=120s
```

**Common trap:** the endpoint needs 2s and `timeoutSeconds` defaults to 1. A very high `failureThreshold` or `initialDelaySeconds` only postpones the restarts, and switching the path to `/` breaks the rules of the task: give the probe a `timeoutSeconds` of 3 or more.

---

## Question 9: Exit code of a crashed container (4%)

> Server: `ssh ckad9977`

```bash
for i in $(seq 1 30); do
  c=$(kubectl -n importer get pods -l app=importer -o jsonpath='{.items[0].status.containerStatuses[0].lastState.terminated.exitCode}')
  [ -n "$c" ] && break; sleep 2
done
echo "$c" > /opt/course/9/exit-code.txt
kubectl -n importer set env deploy/importer --from=configmap/importer-config
kubectl -n importer rollout status deploy/importer --timeout=120s
```

**Common trap:** the exit code is in `.status.containerStatuses[0].lastState.terminated.exitCode` (`kubectl describe pod` shows `Last State: Terminated, Exit Code: 3`). Typing the value into the Deployment instead of referencing the ConfigMap does not count.

---

## Question 10: Top memory consumer in labeled namespaces (4%)

> Server: `ssh ckad9999`

```bash
for i in $(seq 1 40); do
  n=$(for ns in $(kubectl get ns -l team=data -o jsonpath='{.items[*].metadata.name}'); do kubectl top pod -n $ns --no-headers 2>/dev/null; done | wc -l)
  [ "$n" -ge 3 ] && break; sleep 5
done
top=$(for ns in $(kubectl get ns -l team=data -o jsonpath='{.items[*].metadata.name}'); do
  kubectl top pod -n $ns --no-headers | awk -v ns=$ns '{print ns"/"$1, $3}'
done | sort -k2 -h | tail -1 | cut -d' ' -f1)
echo "$top" > /opt/course/10/top.txt
kubectl logs -n ${top%/*} ${top#*/} -c worker > /opt/course/10/worker.log
cat /opt/course/10/top.txt
```

**Common trap:** the biggest Pod of the cluster (`ops-x/bigjob`) is in a namespace without `team=data`. `kubectl logs` without `-c` picks the first container (`sidecar`).

---

## Question 11: Harden nginx (4%)

> Server: `ssh ckad9988`

```bash
kubectl -n hardened patch deploy secure-web --type=strategic -p '{"spec":{"template":{"spec":{
  "securityContext":{"runAsUser":101,"runAsGroup":101,"runAsNonRoot":true},
  "volumes":[{"name":"cache","emptyDir":{}},{"name":"run","emptyDir":{}},{"name":"tmp","emptyDir":{}}],
  "containers":[{"name":"nginx",
    "securityContext":{"readOnlyRootFilesystem":true,"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]}},
    "volumeMounts":[{"name":"cache","mountPath":"/var/cache/nginx"},{"name":"run","mountPath":"/var/run"},{"name":"tmp","mountPath":"/tmp"}]}]}}}}'
kubectl -n hardened rollout status deploy/secure-web --timeout=120s
```

**Common trap:** with `readOnlyRootFilesystem` nginx cannot write `/var/cache/nginx` and its pid file in `/var/run`. Add `emptyDir` volumes, or the Pods crash.

---

## Question 12: RBAC with resourceNames across namespaces (4%)

> Server: `ssh ckad9977`

```bash
kubectl -n team-x create role reader --verb=get --resource=secrets --resource-name=app-config
kubectl -n team-x patch role reader --type=json -p '[{"op":"add","path":"/rules/-","value":{"apiGroups":[""],"resources":["configmaps"],"verbs":["create"]}}]'
kubectl -n team-x create rolebinding reader --role=reader --serviceaccount=team-x:reader
kubectl -n metrics create role pod-lister --verb=list --resource=pods
kubectl -n metrics create rolebinding reader-pods --role=pod-lister --serviceaccount=team-x:reader
```

Also accepted: a ClusterRole bound with a RoleBinding in namespace `metrics` (a RoleBinding limits a ClusterRole to its namespace).

**Common trap:** without `resourceNames: [app-config]` the Role grants every Secret. `list` cannot be limited by `resourceNames`, so do not add it. "Nothing more" is checked: the usual `--verb=get,list,watch` on Pods, or `get` on ConfigMaps, fails.

---

## Question 13: LimitRange with a limit/request ratio (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n batch-limits describe limitrange limits
sed -i -e 's/cpu: 800m/cpu: 500m/' -e 's/memory: 512Mi/memory: 256Mi/' -e '0,/cpu: 100m/s//cpu: 250m/' /opt/course/13/pod.yaml
kubectl apply -f /opt/course/13/pod.yaml
kubectl -n batch-limits wait --for=condition=Ready pod/batch-runner --timeout=90s
```

**Common trap:** `maxLimitRequestRatio: cpu: 2` means a 500m limit needs at least 250m request. The memory request may stay at the minimum 64Mi.

---

## Question 14: Secret updates and subPath (4%)

> Server: `ssh ckad9988`

```bash
kubectl -n notify patch secret smtp -p '{"stringData":{"password":"n3w-pass"}}'
kubectl -n notify patch deploy notifier --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/volumeMounts","value":[{"name":"smtp","mountPath":"/etc/smtp"}]}]'
kubectl -n notify rollout status deploy/notifier --timeout=120s
```

**Common trap:** files mounted with `subPath` never receive updates. Mount the whole Secret as a directory at `/etc/smtp`. Patch the value with `stringData` or a base64 value in `data`.

---

## Question 15: automountServiceAccountToken (4%)

> Server: `ssh ckad9977`

```bash
kubectl -n tokens patch sa restricted -p '{"automountServiceAccountToken":false}'
kubectl -n tokens patch deploy api -p '{"spec":{"template":{"spec":{"automountServiceAccountToken":true}}}}'
kubectl -n tokens rollout restart deploy/worker
kubectl -n tokens rollout status deploy/api --timeout=120s
kubectl -n tokens rollout status deploy/worker --timeout=120s
```

**Common trap:** the Pod-level `automountServiceAccountToken: true` overrides the ServiceAccount's `false`. Running Pods keep their token until they are recreated: restart `worker`. A projected `serviceAccountToken` volume mounted at the default path on `api` also works.

---

## Question 16: Three-tier shop behind an Ingress (8%)

> Server: `ssh ckad9999`

Faults to find: Service `api` selects `app: api-server`; Service `frontend` targets port 8080 (nginx listens on 80); NetworkPolicy `api-allow` allows `role: frontend`, which no Pod has.

```bash
kubectl -n storefront get svc,ep,netpol,ingress
kubectl -n storefront set selector svc api app=api
kubectl -n storefront patch svc frontend --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
kubectl -n storefront patch networkpolicy api-allow --type=json -p '[{"op":"replace","path":"/spec/ingress/0/from/0/podSelector/matchLabels","value":{"app":"frontend"}}]'
```

Also accepted: adding the label `role: frontend` to the frontend Pod template instead of changing the policy.

**Common trap:** deleting the NetworkPolicy makes it work but breaks the requirement. Check each hop on its own: `kubectl get ep`, then `wget` from a frontend Pod to the api Pod IP. An empty `podSelector` in `from` lets every Pod of `storefront` in, which also fails.

---

## Question 17: Deployment that never starts (8%)

> Server: `ssh ckad9988`

Faults to find: the env refers to key `db_host` (the key is `DB_HOST`); the volume refers to Secret `orders-tls` (it is `orders-cert`); `runAsNonRoot: true` with an image that runs as root, which needs a `runAsUser` other than 0.

```bash
kubectl -n orders describe pod -l app=orders | grep -iE 'warning|error' | head
kubectl -n orders patch deploy orders --type=json -p '[
 {"op":"replace","path":"/spec/template/spec/volumes/1/secret/secretName","value":"orders-cert"},
 {"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/configMapKeyRef/key","value":"DB_HOST"},
 {"op":"add","path":"/spec/template/spec/securityContext/runAsUser","value":1000}]'
kubectl -n orders rollout status deploy/orders --timeout=120s
```

**Common trap:** the errors show up one after another (`FailedMount`, then `CreateContainerConfigError` twice). Removing `runAsNonRoot` removes a security setting, which the task forbids.

---

## Question 18: Client to API across namespaces (8%)

> Server: `ssh ckad9977`

Faults to find: Service `api` uses `targetPort: http`, but the container port is named `web`; `api-ingress` allows namespaces with `team: edge`, but namespace `edge` has `team: frontdoor`; `client-egress` allows no DNS.

```bash
kubectl -n core get ep api
kubectl -n core patch svc api --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":"web"}]'
kubectl label namespace edge team=edge --overwrite
kubectl -n edge patch networkpolicy client-egress --type=json -p '[{"op":"add","path":"/spec/egress/-","value":{"ports":[{"protocol":"UDP","port":53},{"protocol":"TCP","port":53}]}}]'
sleep 5; kubectl -n edge exec client -- curl -s -m 5 http://api.core
```

**Common trap:** an Endpoints object without ports or addresses means the targetPort name does not match. Deleting a policy instead of fixing it fails the task. Open only port 53 without `to:`: a rule that also opens 8080 everywhere lets `client` reach other Pods.

---

## Question 19: Blue/green switch (8%)

> Server: `ssh ckad9999`

Faults to find: green mounts key `default.conf`, but ConfigMap `green-conf` has `green.conf`; the green readiness probe checks 8080 (nginx listens on 80); Service `checkout` selects only `app: checkout`, which matches both colors.

```bash
kubectl -n checkout describe pod -l version=green | grep -iE 'warning|failed' | head
kubectl -n checkout patch deploy checkout-green --type=json -p '[
 {"op":"replace","path":"/spec/template/spec/volumes/0/configMap/items","value":[{"key":"green.conf","path":"default.conf"}]},
 {"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/port","value":80}]'
kubectl -n checkout rollout status deploy/checkout-green --timeout=120s
kubectl -n checkout patch svc checkout -p '{"spec":{"selector":{"app":"checkout","version":"green"}}}'
kubectl -n checkout scale deploy checkout-blue --replicas=0
```

**Common trap:** scaling blue to 0 hides a too-broad selector, but the task asks for a Service that selects only green.

---

## Question 20: Job with a PVC that never binds (8%)

> Server: `ssh ckad9988`

Faults to find: the PVC uses StorageClass `standardd`; env `TOKEN` uses key `api-token` (the key is `token`); the command is `/bin/bash`, which busybox does not have.

```bash
kubectl -n reports delete job nightly-report --wait=true
kubectl -n reports delete pvc report-data --wait=true
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: report-data, namespace: reports}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: standard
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
        command: ["/bin/sh", "-c", "echo \"report for $TOKEN\" > /out/report.txt && cat /out/report.txt"]
        env:
        - name: TOKEN
          valueFrom:
            secretKeyRef: {name: report-creds, key: token}
        volumeMounts: [{name: out, mountPath: /out}]
YAML
kubectl -n reports wait --for=condition=complete job/nightly-report --timeout=120s
```

**Common trap:** a PVC's StorageClass and a Job's Pod template cannot be changed. Delete the Job first (its Pod holds the PVC), then the PVC, and recreate both.
