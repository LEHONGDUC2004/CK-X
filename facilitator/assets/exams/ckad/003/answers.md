# CKAD-003 Real-Exam Simulation 3 — Answers

19 tasks, 100%, weighted like the CKAD curriculum: Design & Build 20, Deployment 20, Observability & Maintenance 15, Environment/Configuration/Security 25, Services & Networking 20. Pass mark of the real exam: 66%.

Every task names its server. Run `ssh <server>` first: each server has its own cluster.

---

## Question 1: Fix a Dockerfile (5%)

> Server: `ssh ckad9977`

```bash
cd /opt/course/1/inventory
docker build -t inventory-api:1.0 .            # COPY failed: site/index.html not found
sed -i 's#^COPY site/index.html#COPY html/index.html#' Dockerfile
docker build -t inventory-api:1.0 .
docker run -d --name inventory -p 8080:80 inventory-api:1.0
curl -s http://localhost:8080 > /opt/course/1/response.txt
```

**Common trap:** `-p 80:8080` (host:container reversed). The first number is the host port.

---

## Question 2: StatefulSet with headless Service (5%)

> Server: `ssh ckad9999`

```yaml
apiVersion: v1
kind: Service
metadata: {name: kv, namespace: kvstore}
spec:
  clusterIP: None
  selector: {app: kv}
  ports: [{port: 80}]
---
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: kv, namespace: kvstore}
spec:
  serviceName: kv
  replicas: 3
  selector:
    matchLabels: {app: kv}
  template:
    metadata:
      labels: {app: kv}
    spec:
      containers:
      - name: kv
        image: nginx:1.25-alpine
        volumeMounts: [{name: data, mountPath: /usr/share/nginx/html}]
  volumeClaimTemplates:
  - metadata: {name: data}
    spec:
      accessModes: [ReadWriteOnce]
      storageClassName: standard
      resources: {requests: {storage: 100Mi}}
```

```bash
kubectl -n kvstore get pods,pvc
kubectl -n kvstore exec kv-1 -- nslookup kv-0.kv.kvstore.svc.cluster.local
```

**Common trap:** a normal ClusterIP Service. Per-Pod DNS names (`kv-0.kv`) only exist with a headless Service.

---

## Question 3: Wait for a dependency (5%)

> Server: `ssh ckad9988`

```bash
kubectl -n orders logs deploy/api            # cannot reach db:5432
kubectl -n orders expose deploy db --name=db --port=5432
kubectl -n orders edit deploy api
```

```yaml
    spec:
      initContainers:
      - name: wait-for-db
        image: busybox:1.36
        command: ["sh", "-c", "until nslookup db.orders.svc.cluster.local; do sleep 2; done"]
```

**Common trap:** adding only the initContainer. Without Service `db` the Pod waits in `Init:0/1` forever.

---

## Question 4: Static PV and PVC (5%)

> Server: `ssh ckad9977`

```yaml
apiVersion: v1
kind: PersistentVolume
metadata: {name: archive-pv}
spec:
  capacity: {storage: 200Mi}
  accessModes: [ReadWriteOnce]
  storageClassName: manual
  persistentVolumeReclaimPolicy: Retain
  hostPath: {path: /mnt/archive}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: archive-pvc, namespace: archive}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: manual
  resources: {requests: {storage: 200Mi}}
```

Then a Pod `archiver` with the claim mounted at `/archive`.

**Common trap:** leaving out `storageClassName: manual` in the PVC. The default StorageClass then provisions a new volume instead of binding `archive-pv`.

---

## Question 5: Pause and resume a rollout (6%)

> Server: `ssh ckad9988`

```bash
kubectl -n shopfront rollout pause deploy catalog
kubectl -n shopfront set image deploy/catalog nginx=nginx:1.26-alpine
kubectl -n shopfront set resources deploy/catalog --requests=cpu=50m,memory=32Mi
kubectl -n shopfront rollout resume deploy catalog
kubectl -n shopfront rollout history deploy catalog      # revisions 1 and 2 only
```

**Common trap:** making the two changes without pausing: each one starts its own rollout and revision.

---

## Question 6: Helm chart from a directory (5%)

> Server: `ssh ckad9999`

```bash
helm template webapp /opt/course/6/chart --set replicaCount=3 > /opt/course/6/rendered.yaml
helm install webapp /opt/course/6/chart -n web --set replicaCount=2
helm upgrade webapp /opt/course/6/chart -n web --reuse-values --set image.tag=1.26-alpine
helm get values webapp -n web
```

**Common trap:** `helm upgrade` without `--reuse-values` resets `replicaCount` to the chart default.

---

## Question 7: Recreate strategy (5%)

> Server: `ssh ckad9977`

```bash
kubectl -n reports-db logs deploy/reports          # lock held by <old pod>
kubectl -n reports-db patch deploy reports -p '{"spec":{"strategy":{"type":"Recreate","rollingUpdate":null}}}'
kubectl -n reports-db rollout status deploy reports
```

**Common trap:** `type: Recreate` while keeping the `rollingUpdate` block; the API rejects it. Set `rollingUpdate` to null.

---

## Question 8: Chart versions (4%)

> Server: `ssh ckad9988`

```bash
helm repo update
helm search repo course/ingress-lite --versions > /opt/course/8/versions.txt
helm install edge course/ingress-lite --version 1.1.0 -n edge
```

**Common trap:** `helm search repo` without `--versions` shows only the latest version.

---

## Question 9: Readiness probe with a header (5%)

> Server: `ssh ckad9999`

```yaml
        readinessProbe:
          httpGet:
            path: /ready
            port: 8080
            httpHeaders:
            - name: X-Probe
              value: k8s
          periodSeconds: 5
```

**Common trap:** pointing the probe at `/` instead. The Pods become Ready, but the probe no longer checks readiness.

---

## Question 10: CrashLoopBackOff (5%)

> Server: `ssh ckad9977`

```bash
kubectl -n jobs-api logs deploy/worker --previous | grep FATAL > /opt/course/10/error.txt
kubectl -n jobs-api get events --field-selector type=Warning > /opt/course/10/warnings.txt
kubectl -n jobs-api set env deploy/worker MODE=queue
kubectl -n jobs-api rollout status deploy worker
```

**Common trap:** `kubectl get events | grep Warning` also keeps the header; prefer the field selector.

---

## Question 11: Removed beta APIs (5%)

> Server: `ssh ckad9988`

```yaml
# ingress.yaml: v1 needs pathType and the new backend structure
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: legacy, namespace: legacy-apps}
spec:
  ingressClassName: nginx
  rules:
  - host: legacy.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: legacy
            port: {number: 80}
```

```bash
sed -i 's#policy/v1beta1#policy/v1#' /opt/course/11/pdb.yaml
kubectl apply -f /opt/course/11/ingress.yaml -f /opt/course/11/pdb.yaml
```

**Common trap:** changing only the `apiVersion` of the Ingress; `serviceName`/`servicePort` no longer exist in v1.

---

## Question 12: envFrom with prefix (6%)

> Server: `ssh ckad9999`

```bash
kubectl -n settings set env deploy/portal-ui --from=configmap/app-settings --prefix=APP_
kubectl -n settings edit deploy portal-ui      # add env API_KEY from secretKeyRef api-key/KEY
kubectl -n settings patch cm app-settings -p '{"data":{"PAGE_SIZE":"50"}}'
kubectl -n settings rollout restart deploy portal-ui
kubectl -n settings exec deploy/portal-ui -- printenv | grep -E 'APP_|API_KEY'
```

**Common trap:** expecting running Pods to pick up a changed ConfigMap in their environment. Environment variables are read at start; restart the rollout.

---

## Question 13: ClusterRole and Role (5%)

> Server: `ssh ckad9988`

```bash
kubectl create clusterrole ns-reader --verb=get,list,watch --resource=namespaces
kubectl create clusterrolebinding auditor-ns-reader --clusterrole=ns-reader --serviceaccount=audit:auditor
kubectl -n audit create role cm-editor --verb=get,list,update,patch --resource=configmaps
kubectl -n audit create rolebinding auditor-cm-editor --role=cm-editor --serviceaccount=audit:auditor
kubectl auth can-i list namespaces --as=system:serviceaccount:audit:auditor
```

**Common trap:** a RoleBinding to the ClusterRole. Namespaces are cluster-scoped, so only a ClusterRoleBinding grants listing them.

---

## Question 14: Read-only root filesystem (5%)

> Server: `ssh ckad9977`

```yaml
    spec:
      securityContext:
        seccompProfile: {type: RuntimeDefault}
      volumes:
      - name: tmp
        emptyDir: {}
      containers:
      - name: heartbeat
        securityContext:
          readOnlyRootFilesystem: true
          runAsUser: 1000
          runAsNonRoot: true
        volumeMounts:
        - name: tmp
          mountPath: /tmp
```

**Common trap:** forgetting the `/tmp` volume; the app then exits with "Read-only file system".

---

## Question 15: Projected ServiceAccount token (5%)

> Server: `ssh ckad9999`

```yaml
    spec:
      serviceAccountName: vault-client
      volumes:
      - name: vault-token
        projected:
          sources:
          - serviceAccountToken:
              audience: vault
              expirationSeconds: 3600
              path: token
      containers:
      - name: busybox
        volumeMounts:
        - name: vault-token
          mountPath: /var/run/vault
```

**Common trap:** no `audience`. The token is then issued for the API server, and Vault rejects it.

---

## Question 16: Immutable ConfigMaps (4%)

> Server: `ssh ckad9988`

```yaml
apiVersion: v1
kind: ConfigMap
metadata: {name: rates-v2, namespace: pricing}
immutable: true
data: {RATE: "1.2"}
```

```bash
kubectl apply -f rates-v2.yaml
kubectl -n pricing edit deploy pricer            # envFrom configMapRef: rates-v2
kubectl -n pricing patch cm rates-v1 -p '{"immutable":true}'
kubectl -n pricing exec deploy/pricer -- printenv RATE
```

**Common trap:** editing `rates-v1` to 1.2. The task wants a new, immutable ConfigMap and the old one kept.

---

## Question 17: Egress to another namespace (7%)

> Server: `ssh ckad9977`

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: client-egress, namespace: frontend}
spec:
  podSelector:
    matchLabels: {app: client}
  policyTypes: [Egress]
  egress:
  - to:
    - namespaceSelector:
        matchLabels: {kubernetes.io/metadata.name: backend}
      podSelector:
        matchLabels: {app: api}
    ports:
    - {protocol: TCP, port: 8080}
  - ports:
    - {protocol: UDP, port: 53}
    - {protocol: TCP, port: 53}
```

**Common trap:** a `podSelector` alone. Without a `namespaceSelector` it only matches Pods in the policy's own namespace.

---

## Question 18: Session affinity and NodePort (6%)

> Server: `ssh ckad9999`

```bash
kubectl -n chat expose deploy chat --name=chat --port=80 --session-affinity=ClientIP
kubectl -n chat expose deploy chat --name=chat-np --type=NodePort --port=80
kubectl -n chat edit svc chat-np                  # nodePort: 30180
```

**Common trap:** looking for session affinity on the Deployment. It is a field of the Service.

---

## Question 19: Hosts, Exact paths and a catch-all (7%)

> Server: `ssh ckad9988`

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: multi, namespace: multi}
spec:
  ingressClassName: nginx
  rules:
  - host: api.local
    http:
      paths:
      - {path: /, pathType: Prefix, backend: {service: {name: api, port: {number: 80}}}}
  - host: admin.local
    http:
      paths:
      - {path: /dashboard, pathType: Exact, backend: {service: {name: admin, port: {number: 80}}}}
      - {path: /, pathType: Prefix, backend: {service: {name: fallback, port: {number: 80}}}}
  - http:                      # no host: every other host
      paths:
      - {path: /, pathType: Prefix, backend: {service: {name: fallback, port: {number: 80}}}}
```

Also accepted for other hosts: `spec.defaultBackend` (Service `fallback`) on `multi`, or a second Ingress `multi-default` that has only a default backend.

Verify: `curl -H 'Host: admin.local' http://<node>/dashboard/settings` must answer `fallback-ok`.

**Common trap:** `Prefix` for `/dashboard`: then `/dashboard/settings` also reaches `admin`. Second trap: ingress-nginx serves a request for `admin.local` only from the paths of `admin.local`; a host-less rule does not catch `/dashboard/settings` there, so `admin.local` needs its own `/` (Prefix) path to `fallback`. Exact matches win over Prefix, so `/dashboard` still reaches `admin`.
