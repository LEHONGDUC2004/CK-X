# CKAD Weak-Spot Drill (ckad-027): Answers

All questions run on `ssh ckad9999`. After every task, **verify** with `kubectl get ... -o yaml` / `kubectl get ep`.

---

## Question 1 | ClusterIP Service with an exact selector

Trap: `kubectl create service clusterip api-svc` sets selector `app=api-svc`, and `kubectl expose deploy api-server` copies the Deployment's selector. Both are worth checking.

```bash
kubectl -n drill-svc expose deploy api-server --name=api-svc --port=80 --target-port=8080
kubectl -n drill-svc get svc api-svc -o jsonpath='{.spec.selector}'; echo   # must be {"app":"api"}
kubectl -n drill-svc get ep api-svc                                          # 2 IPs
```

## Question 2 | NodePort Service

`kubectl expose` cannot set the nodePort, so generate YAML and edit it:

```bash
kubectl -n drill-svc expose deploy shop --name=shop-public --type=NodePort --port=80 --target-port=8080 \
  --dry-run=client -o yaml > q2.yaml
# add under ports[0]:   nodePort: 30091
kubectl apply -f q2.yaml
kubectl -n drill-svc get svc,ep shop-public
```

## Question 3 | Broken Service

```bash
kubectl -n drill-svc get ep cart-svc                    # <none>: selector problem
kubectl -n drill-svc get pods --show-labels             # pods are app=cart, version=v2
kubectl -n drill-svc get deploy cart -o jsonpath='{..ports}'; echo   # containerPort 8080 (name web)
kubectl -n drill-svc edit svc cart-svc
#   selector: app: cart, version: v2
#   ports: - port: 80, targetPort: 8080   (or targetPort: web)
kubectl -n drill-svc get ep cart-svc                    # IPs on :8080
```

## Question 4 | CRD

Docs: search "CustomResourceDefinition" → *Extend the Kubernetes API with CustomResourceDefinitions*.

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: widgets.drill.example.com      # <plural>.<group>
spec:
  group: drill.example.com
  scope: Namespaced
  names:
    plural: widgets
    singular: widget
    kind: Widget
    shortNames: [wd]
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required: [size, color]
            properties:
              size:  {type: integer}
              color: {type: string}
---
apiVersion: drill.example.com/v1
kind: Widget
metadata: {name: demo, namespace: drill-crd}
spec: {size: 3, color: blue}
```

Apply the CRD first and wait until `kubectl get crd widgets.drill.example.com` shows it, then apply the Widget. Check: `kubectl -n drill-crd get wd`.

## Question 5 | StorageClass

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: {name: slow-local}
provisioner: kubernetes.io/no-provisioner
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Retain
allowVolumeExpansion: true
```

## Question 6 | Sidecar with a shared emptyDir

```yaml
apiVersion: v1
kind: Pod
metadata: {name: log-pod, namespace: drill-pod}
spec:
  volumes:
  - name: logs
    emptyDir: {}
  containers:
  - name: app
    image: busybox
    command: ["sh","-c","while true; do date >> /var/log/app/app.log; sleep 5; done"]
    volumeMounts: [{name: logs, mountPath: /var/log/app}]
  - name: tailer
    image: busybox
    command: ["sh","-c","tail -F /var/log/app/app.log"]
    volumeMounts: [{name: logs, mountPath: /var/log/app}]
```

```bash
kubectl -n drill-pod logs log-pod -c tailer
```

## Question 7 | ConfigMap via envFrom, a single Secret key via secretKeyRef

```bash
kubectl -n drill-cfg create cm web-cfg --from-literal=MODE=prod --from-literal=PORT=8080
kubectl -n drill-cfg create secret generic web-sec --from-literal=DB_USER=admin \
  --from-literal=DB_PASS=s3cr3t --from-literal=API_TOKEN=xyz-789
kubectl -n drill-cfg run web --image=nginx --dry-run=client -o yaml > q7.yaml
```

```yaml
    envFrom:
    - configMapRef: {name: web-cfg}
    env:
    - name: DATABASE_PASSWORD
      valueFrom:
        secretKeyRef: {name: web-sec, key: DB_PASS}
```

```bash
kubectl -n drill-cfg exec web -- printenv MODE PORT DATABASE_PASSWORD
```

## Question 8 | CronJob

```bash
kubectl -n drill-batch create cronjob report --image=busybox --schedule='*/15 * * * *' \
  --dry-run=client -o yaml -- sh -c 'echo report-$(date +%F)' > q8.yaml
```

Add to the yaml: `concurrencyPolicy: Forbid`, `successfulJobsHistoryLimit: 2`, `failedJobsHistoryLimit: 1` under `spec`, and `restartPolicy: Never` in the pod template. Without `sh -c`, `$(date +%F)` is **not** expanded, because no shell runs it. Test it:

```bash
kubectl -n drill-batch create job test --from=cronjob/report && kubectl -n drill-batch logs job/test
```

## Question 9 | Job

```bash
kubectl -n drill-batch create job count-job --image=busybox --dry-run=client -o yaml \
  -- sh -c 'echo Hello from count-job' > q9.yaml
```

```yaml
spec:
  completions: 3
  parallelism: 2
  backoffLimit: 2
  activeDeadlineSeconds: 120
  template:
    spec:
      restartPolicy: Never
```

## Question 10 | NetworkPolicy: OR vs AND

Two **separate** `from` entries mean OR. Putting `podSelector` and `namespaceSelector` in the **same** entry would mean AND.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: db-allow, namespace: drill-net}
spec:
  podSelector:
    matchLabels: {app: db}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels: {role: api}
    - namespaceSelector:
        matchLabels: {purpose: monitoring}
    ports:
    - protocol: TCP
      port: 5432
```
