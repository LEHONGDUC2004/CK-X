# CKA-003 Real-Exam Simulation 3 — Answers

16 tasks, 100%, weighted like the CKA curriculum: Troubleshooting 30, Cluster Architecture 25, Services & Networking 20, Workloads & Scheduling 15, Storage 10. Pass mark of the real exam: 66%.

Kubernetes v1.37, clusters built with kubeadm (kind). Every task names its server: run `ssh <server>` first, each server has its own cluster. From a server, `ssh <node-name>` opens a root shell on a node (`cluster1-control-plane`, `cluster1-worker`, `cluster1-worker2`, `cluster2-control-plane`, `cluster2-worker`, `cluster3-control-plane`, `cluster3-worker`). The answers below use `node-exec <node>` for the same thing.

---

## Question 1: Taint and toleration (5%)

> Server: `ssh ckad9999`

```bash
kubectl taint node cluster1-worker2 dedicated=batch:NoSchedule
kubectl -n batch1 patch deploy batch-runner -p '{"spec":{"template":{"spec":{"tolerations":[{"key":"dedicated","operator":"Equal","value":"batch","effect":"NoSchedule"}],"nodeSelector":{"kubernetes.io/hostname":"cluster1-worker2"}}}}}'
kubectl -n batch1 rollout status deploy/batch-runner --timeout=120s
```

**Common trap:** a toleration only allows a node, it does not require it: also pin the Pods to `cluster1-worker2` (nodeSelector or node affinity).

---

## Question 2: HPA on memory with a scale-up policy (5%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: {name: api, namespace: hpa2}
spec:
  scaleTargetRef: {apiVersion: apps/v1, kind: Deployment, name: api}
  minReplicas: 2
  maxReplicas: 8
  metrics:
  - type: Resource
    resource: {name: memory, target: {type: Utilization, averageUtilization: 70}}
  behavior:
    scaleUp:
      policies: [{type: Pods, value: 2, periodSeconds: 60}]
YAML
```

**Common trap:** the policy type for a number of Pods is `Pods`, not `Percent`.

---

## Question 3: Default IngressClass, Exact path, default backend (7%)

> Server: `ssh ckad9999`

```bash
kubectl annotate ingressclass internal ingressclass.kubernetes.io/is-default-class-
kubectl annotate ingressclass nginx ingressclass.kubernetes.io/is-default-class=true
kubectl apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: portal, namespace: ing3}
spec:
  defaultBackend: {service: {name: fallback, port: {number: 80}}}
  rules:
  - host: portal.example.com
    http:
      paths:
      - {path: /docs, pathType: Prefix, backend: {service: {name: docs, port: {number: 80}}}}
      - {path: /status, pathType: Exact, backend: {service: {name: status, port: {number: 80}}}}
YAML
```

**Common trap:** an Ingress without a class gets the default class at creation time: switch the default first. Two default classes block Ingresses without class.

---

## Question 4: Headless Service for a StatefulSet (6%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata: {name: cache, namespace: kv4}
spec:
  clusterIP: None
  selector: {app: cache}
  ports: [{port: 6379}]
---
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: cache, namespace: kv4}
spec:
  serviceName: cache
  replicas: 2
  selector: {matchLabels: {app: cache}}
  template:
    metadata: {labels: {app: cache}}
    spec:
      containers: [{name: cache, image: nginx:1.25-alpine, ports: [{containerPort: 6379}], volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]}]
      volumes: [{name: conf, configMap: {name: cache-conf}}]
YAML
kubectl -n kv4 rollout status sts/cache --timeout=120s
```

**Common trap:** the task asks for a headless Service: `clusterIP: None`. Here a normal ClusterIP Service also gets the Pod names `cache-0.cache` (the Pods set `subdomain: cache`), so only the spec check catches it.

---

## Question 5: Generic ephemeral volume (5%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: scratch, namespace: eph5}
spec:
  volumes:
  - name: work
    ephemeral:
      volumeClaimTemplate:
        spec:
          accessModes: [ReadWriteOnce]
          storageClassName: standard
          resources: {requests: {storage: 32Mi}}
  containers:
  - {name: scratch, image: busybox:1.36, command: ["sh", "-c", "exec sleep 86400"], volumeMounts: [{name: work, mountPath: /work}]}
YAML
kubectl -n eph5 wait --for=condition=Ready pod/scratch --timeout=120s
```

**Common trap:** an `emptyDir` with sizeLimit is not a claim. A generic ephemeral volume is `volumes[].ephemeral.volumeClaimTemplate`; its PVC is `<pod>-<volume>`.

---

## Question 6: Kustomize overlay for a component (6%)

> Server: `ssh ckad9999`

```bash
mkdir -p /opt/course/6/prod
cat > /opt/course/6/prod/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: stats6
resources: [../base]
labels:
- pairs: {env: prod}
images:
- {name: nginx, newTag: 1.26-alpine}
replicas:
- {name: stats, count: 2}
YAML
kubectl apply -k /opt/course/6/prod
kubectl -n stats6 rollout status deploy/stats --timeout=120s
```

**Common trap:** the base stays as it is: image, replicas and label all go into the overlay (`images` with `name: nginx`, `replicas`, `labels`). The checker compares the base files with the originals and renders the overlay: changing the live objects with `scale`/`set image`/`label` is not enough.

---

## Question 7: PriorityClass and preemption (5%)

> Server: `ssh ckad9988`

```bash
kubectl apply -f - <<'YAML'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: critical}
value: 1000000
globalDefault: false
preemptionPolicy: PreemptLowerPriority
---
apiVersion: v1
kind: Pod
metadata: {name: urgent, namespace: prio7}
spec:
  priorityClassName: critical
  containers:
  - name: urgent
    image: nginx:1.25-alpine
    resources: {requests: {example.com/dongle: 1}, limits: {example.com/dongle: 1}}
YAML
kubectl -n prio7 wait --for=condition=Ready pod/urgent --timeout=120s
```

If the Pod is refused with `no PriorityClass with name critical was found`, apply it again: the API server needs a moment to notice a new PriorityClass.

**Common trap:** a PriorityClass alone does nothing: the Pod must set `priorityClassName`. Extended resources need the same request and limit.

---

## Question 8: Long-lived ServiceAccount token (6%)

> Server: `ssh ckad9988`

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Secret
metadata:
  name: deploy-bot-token
  namespace: ci8
  annotations: {kubernetes.io/service-account.name: deploy-bot}
type: kubernetes.io/service-account-token
YAML
kubectl -n ci8 create role deployer --verb=get,list,update --resource=deployments
kubectl -n ci8 create rolebinding deployer --role=deployer --serviceaccount=ci8:deploy-bot
sleep 3
K=/opt/course/8/deploy-bot.kubeconfig
TOKEN=$(kubectl -n ci8 get secret deploy-bot-token -o jsonpath='{.data.token}' | base64 -d)
SERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
kubectl config view --minify --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' | base64 -d > /tmp/c2-ca.crt
kubectl --kubeconfig=$K config set-cluster cluster2 --server=$SERVER --certificate-authority=/tmp/c2-ca.crt --embed-certs=true
kubectl --kubeconfig=$K config set-credentials deploy-bot --token=$TOKEN
kubectl --kubeconfig=$K config set-context deploy-bot --cluster=cluster2 --user=deploy-bot --namespace=ci8
kubectl --kubeconfig=$K config use-context deploy-bot
kubectl --kubeconfig=$K get deployments
```

**Common trap:** `kubectl create token` gives a short-lived token, not the one of the Secret. The Secret needs the annotation `kubernetes.io/service-account.name`.

---

## Question 9: A second scheduler (7%)

> Server: `ssh ckad9988`

```bash
kubectl -n kube-system create configmap my-scheduler-config --from-file=/opt/course/9/my-scheduler-config.yaml
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: my-scheduler, namespace: kube-system}
spec:
  replicas: 1
  selector: {matchLabels: {app: my-scheduler}}
  template:
    metadata: {labels: {app: my-scheduler}}
    spec:
      serviceAccountName: my-scheduler
      containers:
      - name: my-scheduler
        image: registry.k8s.io/kube-scheduler:v1.37.0
        command: ["kube-scheduler", "--config=/etc/kubernetes/my-scheduler/my-scheduler-config.yaml"]
        volumeMounts: [{name: config, mountPath: /etc/kubernetes/my-scheduler}]
      volumes: [{name: config, configMap: {name: my-scheduler-config}}]
YAML
kubectl -n kube-system rollout status deploy/my-scheduler --timeout=180s
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: custom, namespace: sched9}
spec:
  schedulerName: my-scheduler
  containers: [{name: web, image: nginx:1.25-alpine}]
YAML
kubectl -n sched9 wait --for=condition=Ready pod/custom --timeout=120s
```

**Common trap:** the Pod must set `schedulerName: my-scheduler`; otherwise the default scheduler places it. Without the mounted ConfigMap and `--config` the second scheduler does not serve `my-scheduler`. Check with `kubectl get events -n sched9`.

---

## Question 10: StatefulSet PVC retention (5%)

> Server: `ssh ckad9988`

```bash
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: ledger10, namespace: sts10}
spec:
  serviceName: ledger10
  replicas: 2
  persistentVolumeClaimRetentionPolicy: {whenDeleted: Delete, whenScaled: Retain}
  selector: {matchLabels: {app: ledger10}}
  template:
    metadata: {labels: {app: ledger10}}
    spec:
      containers: [{name: web, image: nginx:1.25-alpine, volumeMounts: [{name: data, mountPath: /data}]}]
  volumeClaimTemplates:
  - metadata: {name: data}
    spec:
      accessModes: [ReadWriteOnce]
      storageClassName: standard
      resources: {requests: {storage: 32Mi}}
YAML
kubectl -n sts10 rollout status sts/ledger10 --timeout=180s
kubectl -n sts10 scale sts ledger10 --replicas=1
sleep 10
```

**Common trap:** the default retention is Retain for both cases: set `persistentVolumeClaimRetentionPolicy: {whenDeleted: Delete, whenScaled: Retain}`.

---

## Question 11: CoreDNS stub domain (7%)

> Server: `ssh ckad9988`

```bash
IP=$(kubectl -n corp-dns get svc corp-dns -o jsonpath='{.spec.clusterIP}')
kubectl -n kube-system get configmap coredns -o json | jq --arg ip "$IP" '.data.Corefile += "\ncorp.internal:53 {\n    errors\n    cache 30\n    forward . \($ip)\n}\n"' | kubectl apply -f -
kubectl -n kube-system rollout restart deployment coredns
kubectl -n kube-system rollout status deployment coredns --timeout=120s
```

**Common trap:** the task asks to forward the zone, not to copy its records: add a server block `corp.internal:53 { forward . <corp-dns ClusterIP> }`. `forward` needs an IP, not a name. A `hosts` entry with the record does not count.

---

## Question 12: Pending Pods (7%)

> Server: `ssh ckad9988`

```bash
kubectl -n analytics12 describe pod -l app=analytics | grep -A3 Events
kubectl -n analytics12 patch deploy analytics --type=json -p '[
 {"op":"replace","path":"/spec/template/spec/nodeSelector","value":{"tier":"analytics"}},
 {"op":"replace","path":"/spec/template/spec/containers/0/resources/requests/cpu","value":"200m"}]'
kubectl -n analytics12 rollout status deploy/analytics --timeout=120s
```

**Common trap:** `kubectl describe pod` shows both reasons: no node matches `tier=analytic`, and 64 CPUs fit nowhere. Fixing one still leaves the Pod Pending. Find the prepared node with `kubectl get nodes --show-labels`. Lower the CPU request to something the node can give (`200m` here), do not remove it, and do not bypass the scheduler with `nodeName`.

---

## Question 13: PodNodeSelector admission plugin (6%)

> Server: `ssh ckad9977`

```bash
kubectl create namespace edge13
kubectl annotate namespace edge13 scheduler.alpha.kubernetes.io/node-selector=role=edge
node-exec cluster3-control-plane "sed -i 's#--enable-admission-plugins=NodeRestriction\$#--enable-admission-plugins=NodeRestriction,PodNodeSelector#' /etc/kubernetes/manifests/kube-apiserver.yaml"
sleep 20; for i in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
```

**Common trap:** `--enable-admission-plugins` replaces the list: keep `NodeRestriction`. The namespace annotation is `scheduler.alpha.kubernetes.io/node-selector`.

---

## Question 14: kubelet with a missing kubeconfig (7%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-worker <<'NODE'
journalctl -u kubelet --no-pager -n 5 | tail -3
sed -i 's#--kubeconfig=/etc/kubernetes/kubelet-old.conf#--kubeconfig=/etc/kubernetes/kubelet.conf#' /etc/systemd/system/kubelet.service.d/10-kubeadm.conf
systemctl daemon-reload; systemctl enable kubelet; systemctl restart kubelet
NODE
for i in $(seq 1 30); do kubectl get node cluster3-worker | grep -qw Ready && break; sleep 3; done
```

**Common trap:** copying `kubelet.conf` to the wrong name makes the node Ready but leaves the configuration broken; fix the drop-in `10-kubeadm.conf`, then `daemon-reload`.

---

## Question 15: kubectl logs and exec fail (8%)

> Server: `ssh ckad9977`

```bash
kubectl -n logs15 logs logger15 2>&1 | head -2
node-exec cluster3-control-plane <<'NODE'
grep kubelet-client /etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's#--kubelet-client-certificate=/etc/kubernetes/pki/apiserver.crt#--kubelet-client-certificate=/etc/kubernetes/pki/apiserver-kubelet-client.crt#; s#--kubelet-client-key=/etc/kubernetes/pki/apiserver.key#--kubelet-client-key=/etc/kubernetes/pki/apiserver-kubelet-client.key#' /etc/kubernetes/manifests/kube-apiserver.yaml
NODE
sleep 20; for i in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
```

**Common trap:** the API server talks to kubelets with `--kubelet-client-certificate/key`; with its serving certificate the kubelet refuses `nodes/proxy`. Use `apiserver-kubelet-client.crt/key`.

---

## Question 16: kube-scheduler with a missing config file (8%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-control-plane <<'NODE'
crictl ps -a --name kube-scheduler | head -3
crictl logs $(crictl ps -a -q --name kube-scheduler | head -1) 2>&1 | tail -2
sed -i '/--config=\/etc\/kubernetes\/scheduler-config.yaml/d' /etc/kubernetes/manifests/kube-scheduler.yaml
NODE
for i in $(seq 1 40); do kubectl -n waiting16 get deploy waiting16 2>/dev/null | grep -q '2/2' && break; sleep 3; done
```

**Common trap:** `crictl logs` of the exited scheduler container shows the missing `--config` file. Remove the flag (or provide the file).
