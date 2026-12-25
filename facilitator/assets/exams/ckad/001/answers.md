# CKAD-001 Real-Exam Simulation 1 — Answers

19 tasks, 100%, weighted like the CKAD curriculum: Design & Build 20, Deployment 20, Observability & Maintenance 15, Environment/Configuration/Security 25, Services & Networking 20. Pass mark of the real exam: 66%.

Every task names its server. Run `ssh <server>` first: each server has its own cluster.

---

## Question 1: Build arguments, tags and docker save (5%)

> Server: `ssh ckad9988`

```bash
cd /opt/course/1/image
docker build --build-arg VERSION=2.1 -t report-gen:2.1 .
docker tag report-gen:2.1 report-gen:latest
docker save report-gen:2.1 report-gen:latest -o /opt/course/1/report-gen.tar
docker run -d --name report-gen --restart unless-stopped report-gen:2.1
```

**Common trap:** forgetting `--build-arg`. The image then builds fine with the default `VERSION=dev`; check with `docker image inspect report-gen:2.1 | grep VERSION`.

---

## Question 2: DaemonSet on every node (5%)

> Server: `ssh ckad9999`

```bash
kubectl describe node | grep -i taint        # control-plane has NoSchedule
```

```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: node-agent
  namespace: agents
spec:
  selector:
    matchLabels: {app: node-agent}
  template:
    metadata:
      labels: {app: node-agent}
    spec:
      tolerations:
      - key: node-role.kubernetes.io/control-plane
        operator: Exists
        effect: NoSchedule
      containers:
      - name: node-agent
        image: busybox:1.36
        command: ["sleep", "1d"]
```

```bash
kubectl -n agents get pods -o wide            # one Pod per node
```

**Common trap:** no toleration, so the DaemonSet silently skips the tainted control-plane node (DESIRED shows one less than the node count).

---

## Question 3: Parallel Job (5%)

> Server: `ssh ckad9977`

```bash
kubectl create job crunch -n batch --image=busybox:1.36 --dry-run=client -o yaml \
  -- sh -c 'echo crunching $HOSTNAME; sleep 2' > /opt/course/3/job.yaml
vi /opt/course/3/job.yaml
```

```yaml
spec:
  completions: 6
  parallelism: 2
  backoffLimit: 1
  ttlSecondsAfterFinished: 86400
```

```bash
kubectl apply -f /opt/course/3/job.yaml
kubectl -n batch get job crunch -w           # COMPLETIONS 6/6
```

**Common trap:** a very short `ttlSecondsAfterFinished` deletes the Job (and the evidence) soon after it finishes.

---

## Question 4: Adapter container (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n adapter create configmap formatter-script --from-file=/opt/course/4/formatter.sh
kubectl -n adapter get pod legacy -o yaml > legacy.yaml
vi legacy.yaml
```

```yaml
spec:
  volumes:
  - name: logs
    emptyDir: {}
  - name: script
    configMap:
      name: formatter-script
  containers:
  - name: app
    # ...unchanged...
    volumeMounts:
    - name: logs
      mountPath: /var/log/legacy
  - name: formatter
    image: busybox:1.36
    command: ["sh", "/scripts/formatter.sh"]
    volumeMounts:
    - name: logs
      mountPath: /var/log/legacy
    - name: script
      mountPath: /scripts
```

```bash
kubectl replace --force -f legacy.yaml        # containers of a Pod cannot be added in place
kubectl -n adapter logs legacy -c formatter
```

**Common trap:** `kubectl apply` on a running Pod. Containers and volumes of a Pod are immutable; recreate it.

---

## Question 5: Blue/green switch (6%)

> Server: `ssh ckad9988`

```bash
kubectl -n payments get deploy pay-blue -o yaml > green.yaml
vi green.yaml          # name pay-green, color: green (selector + template), image nginx:1.26-alpine
kubectl apply -f green.yaml
kubectl -n payments rollout status deploy pay-green
kubectl -n payments patch svc pay -p '{"spec":{"selector":{"app":"pay","color":"green"}}}'
kubectl -n payments scale deploy pay-blue --replicas=0
kubectl -n payments get endpointslices -l kubernetes.io/service-name=pay
```

**Common trap:** deleting `pay-blue`. Keeping it at 0 replicas is what makes an instant switch back possible.

---

## Question 6: Rolling update with change cause (5%)

> Server: `ssh ckad9977`

```bash
kubectl -n cart set image deploy/cart nginx=nginx:1.26-alpine
kubectl -n cart annotate deploy cart kubernetes.io/change-cause="upgrade to 1.26" --overwrite
kubectl -n cart rollout status deploy cart
kubectl rollout history deployment cart -n cart > /opt/course/6/history.txt
```

**Common trap:** looking for `--record`. It is gone; the `kubernetes.io/change-cause` annotation is what fills the CHANGE-CAUSE column.

---

## Question 7: Helm rollback and values file (5%)

> Server: `ssh ckad9999`

```bash
helm -n monitoring history metrics
helm -n monitoring rollback metrics 1
helm -n monitoring install cache course/cache -f /opt/course/7/values.yaml
helm -n monitoring get values cache > /opt/course/7/cache-values.yaml
kubectl -n monitoring get deploy
```

**Common trap:** `--set replicaCount=2` instead of `-f values.yaml`. The file also sets `podLabels`; read it before installing.

---

## Question 8: Kustomize overlay with generator (4%)

> Server: `ssh ckad9988`

```yaml
# /opt/course/8/staging/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: notes-stg
namePrefix: stg-
resources:
- ../base
configMapGenerator:
- name: notes-env
  envs:
  - app.env
```

```bash
kubectl kustomize /opt/course/8/staging       # the Deployment now references stg-notes-env-<hash>
kubectl apply -k /opt/course/8/staging
kubectl -n notes-stg exec deploy/stg-notes -- printenv LOG_LEVEL
```

**Common trap:** `files:` instead of `envs:`. That creates one key named `app.env` instead of the variable `LOG_LEVEL`.

---

## Question 9: Startup probe (5%)

> Server: `ssh ckad9977`

```yaml
      containers:
      - name: app
        startupProbe:
          exec:
            command: ["cat", "/tmp/ready"]
          periodSeconds: 5
          failureThreshold: 12
        # livenessProbe stays as it is
```

```bash
kubectl -n startup edit deploy slowstart
kubectl -n startup get pods -w        # Ready after ~25s, RESTARTS 0
```

**Common trap:** raising the liveness `initialDelaySeconds` instead. It works by luck and slows down failure detection forever; the startup probe only guards the start.

---

## Question 10: Pending Pods (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n reporting get pods                       # Pending
kubectl -n reporting describe pod -l app=report | grep -A3 Events
kubectl -n reporting get events --field-selector reason=FailedScheduling -o jsonpath='{.items[0].message}' > /opt/course/10/reason.txt
kubectl get nodes --show-labels | grep disktype     # disktype=ssd
kubectl -n reporting patch deploy report -p '{"spec":{"template":{"spec":{"nodeSelector":{"disktype":"ssd"}}}}}'
kubectl -n reporting rollout status deploy report
```

**Common trap:** deleting the nodeSelector. The Pods then run, but not where the task requires.

---

## Question 11: kubectl top and logs (5%)

> Server: `ssh ckad9988`

```bash
kubectl top pod -n crunchers --sort-by=cpu
kubectl top pod -n crunchers --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > /opt/course/11/pod.txt
kubectl -n crunchers logs $(cat /opt/course/11/pod.txt) -c worker > /opt/course/11/logs.txt
kubectl top node > /opt/course/11/nodes.txt
```

**Common trap:** `kubectl logs -l ...` over the whole namespace; the task asks for one Pod's logs only.

---

## Question 12: Projected volume (6%)

> Server: `ssh ckad9977`

```yaml
    spec:
      volumes:
      - name: portal
        projected:
          sources:
          - configMap:
              name: portal-config
              items:
              - key: settings.json
                path: config/settings.json
          - secret:
              name: portal-creds
              items:
              - key: token
                path: secrets/token
                mode: 0400
      containers:
      - name: nginx
        volumeMounts:
        - name: portal
          mountPath: /etc/portal
```

```bash
kubectl -n portal edit deploy portal
kubectl -n portal exec deploy/portal -- ls -lL /etc/portal/secrets    # -r-------- token
```

**Common trap:** `mode: 400` without the leading zero in YAML is decimal 400, not octal 0400.

---

## Question 13: ServiceAccount token Secret (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n ci create sa builder
kubectl -n ci patch sa builder -p '{"automountServiceAccountToken":false}'
```

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: builder-token
  namespace: ci
  annotations:
    kubernetes.io/service-account.name: builder
type: kubernetes.io/service-account-token
```

```bash
kubectl apply -f secret.yaml
kubectl -n ci get secret builder-token -o jsonpath='{.data.token}' | base64 -d > /opt/course/13/token
```

**Common trap:** saving the token still base64-encoded (`jsonpath` output without `base64 -d`).

---

## Question 14: LimitRange defaults, quota and QoS (5%)

> Server: `ssh ckad9988`

```yaml
apiVersion: v1
kind: LimitRange
metadata: {name: defaults, namespace: team}
spec:
  limits:
  - type: Container
    defaultRequest: {cpu: 100m, memory: 64Mi}
    default: {cpu: 200m, memory: 128Mi}
---
apiVersion: v1
kind: ResourceQuota
metadata: {name: team-quota, namespace: team}
spec:
  hard:
    pods: "5"
    requests.cpu: "1"
    limits.memory: 1Gi
```

```bash
kubectl apply -f team.yaml
kubectl -n team run probe --image=nginx:1.25-alpine
kubectl -n team get pod probe -o jsonpath='{.spec.containers[0].resources}'
```

`steady` is `Guaranteed` only when **every** container sets requests equal to limits for **both** CPU and memory. Setting only limits is enough, because requests then default to the limits:

```yaml
apiVersion: v1
kind: Pod
metadata: {name: steady, namespace: team}
spec:
  containers:
  - name: steady
    image: nginx:1.25-alpine
    resources:
      limits: {cpu: 200m, memory: 128Mi}
```

```bash
kubectl apply -f steady.yaml
kubectl -n team get pod -o custom-columns=NAME:.metadata.name,QOS:.status.qosClass > /opt/course/14/qos.txt
cat /opt/course/14/qos.txt
# NAME       QOS
# old-cron   BestEffort
# probe      Burstable
# steady     Guaranteed
```

**Common traps:**
- creating the Pod before the LimitRange. Defaults are applied only at admission time, so `old-cron` stays `BestEffort`.
- `probe` declares no resources but is **not** `BestEffort`: the LimitRange gave it requests lower than its limits, so it is `Burstable`.
- setting only CPU for `steady`: the LimitRange then adds memory 64Mi/128Mi and the Pod becomes `Burstable`.
- writing the file before `steady` exists.

---

## Question 15: runAsUser, runAsGroup, fsGroup (5%)

> Server: `ssh ckad9977`

```bash
kubectl -n uploads patch deploy uploader -p '{"spec":{"template":{"spec":{"securityContext":{"runAsUser":2000,"runAsGroup":3000,"fsGroup":3000}}}}}'
kubectl -n uploads rollout status deploy uploader
kubectl -n uploads exec deploy/uploader -- sh -c 'id; ls -ln /data'
```

**Common trap:** putting `fsGroup` on the container. It exists only in the Pod-level `securityContext`.

---

## Question 16: Custom resources (4%)

> Server: `ssh ckad9999`

```bash
kubectl get databases.stable.example.com -A --no-headers | awk '{print $1"/"$2}' | sort > /opt/course/16/databases.txt
kubectl -n dbs-a patch databases.stable.example.com orders-db --type=merge -p '{"spec":{"size":20}}'
kubectl -n dbs-b delete databases.stable.example.com tmp-db
```

**Common trap:** `"size":"20"`. The schema says integer, so the API rejects the patch.

---

## Question 17: NetworkPolicy across namespaces (7%)

> Server: `ssh ckad9988`

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-monitoring, namespace: team-a}
spec:
  podSelector:
    matchLabels: {app: metrics-api}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector:
        matchLabels: {kubernetes.io/metadata.name: monitoring}
      podSelector:                 # same list item = AND
        matchLabels: {role: scraper}
    ports:
    - {protocol: TCP, port: 9090}
```

```bash
kubectl -n monitoring exec scraper -- wget -qO- -T 3 http://metrics-api.team-a:9090     # metrics-ok
kubectl -n monitoring exec intruder -- wget -qO- -T 3 http://metrics-api.team-a:9090    # times out
```

**Common trap:** a `-` before `podSelector`. Two list items mean OR: every Pod in `monitoring` gets in.

---

## Question 18: Named targetPort and headless Service (6%)

> Server: `ssh ckad9977`

```bash
kubectl -n ledger get deploy ledger -o jsonpath='{.spec.template.spec.containers[0].ports}'   # name: http
kubectl -n ledger patch svc ledger -p '{"spec":{"ports":[{"port":80,"targetPort":"http"}]}}'
```

```yaml
apiVersion: v1
kind: Service
metadata: {name: ledger-headless, namespace: ledger}
spec:
  clusterIP: None
  selector: {app: ledger}
  ports: [{port: 80, targetPort: http}]
```

```bash
kubectl -n ledger exec deploy/ledger -- nslookup ledger-headless    # two Pod IPs
```

**Common trap:** `targetPort: 80` works, but the task asks for the port name.

---

## Question 19: TLS Ingress (7%)

> Server: `ssh ckad9999`

```bash
kubectl -n secure create secret tls secure-tls --cert=/opt/course/19/tls.crt --key=/opt/course/19/tls.key
kubectl -n secure create ingress secure --class=nginx \
  --rule='secure.local/app*=app:80,tls=secure-tls' --rule='secure.local/docs*=docs:80,tls=secure-tls'
kubectl -n secure get ingress secure -o yaml | grep -A4 tls
```

**Common trap:** no `tls:` section. ingress-nginx still answers on HTTPS, but with its own default certificate.
