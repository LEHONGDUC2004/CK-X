# CKA-006 Real-Exam Simulation 6 — Answers

20 tasks, 100%, harder than the real exam: 15 tasks of 4% and 5 multi-fault troubleshooting tasks of 8% (40%). Every fault is graded on its own. Pass mark of the real exam: 66%.

Kubernetes v1.37, clusters built with kubeadm (kind). Every task names its server: run `ssh <server>` first, each server has its own cluster. From a server, `ssh <node-name>` opens a root shell on a node (`cluster1-control-plane`, `cluster1-worker`, `cluster1-worker2`, `cluster2-control-plane`, `cluster2-worker`, `cluster3-control-plane`, `cluster3-worker`). The answers below use `node-exec <node>` for the same thing.

---

## Question 1: PodDisruptionBudget and drain (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n pdb1 create pdb pay-pdb --selector=app=pay --min-available=2
kubectl drain cluster1-worker2 --ignore-daemonsets --delete-emptydir-data
```

**Common trap:** create the PDB before draining; `kubectl drain` then evicts one Pod at a time and waits.

---

## Question 2: Quota scoped to a PriorityClass (4%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: ResourceQuota
metadata: {name: premium-pods, namespace: prio2}
spec:
  hard: {pods: "2"}
  scopeSelector:
    matchExpressions: [{scopeName: PriorityClass, operator: In, values: [premium]}]
YAML
```

**Common trap:** a plain quota on `pods` counts every Pod. Use `scopeSelector` with `scopeName: PriorityClass`.

---

## Question 3: Volume permissions with fsGroup (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n perm3 patch deploy writer -p '{"spec":{"template":{"spec":{"securityContext":{"runAsUser":1000,"runAsGroup":1000,"fsGroup":2000}}}}}'
kubectl -n perm3 rollout status deploy/writer --timeout=120s
```

**Common trap:** running as root or a root init container with chmod works around it; the task asks for the Pod security settings: `fsGroup: 2000` adds group 2000 to the processes. On local-path volumes the kubelet does not change ownership, so the group must match the directory.

---

## Question 4: HTTPRoute header match and rewrite (4%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: api, namespace: gw6}
spec:
  parentRefs: [{name: api-gw}]
  hostnames: [api.example.com]
  rules:
  - matches:
    - headers: [{name: x-version, value: v2}]
    - path: {type: PathPrefix, value: /api}
      headers: [{name: x-version, value: v2}]
    backendRefs: [{name: api-v2, port: 80}]
  - matches: [{path: {type: PathPrefix, value: /api}}]
    filters: [{type: URLRewrite, urlRewrite: {path: {type: ReplacePrefixMatch, replacePrefixMatch: /}}}]
    backendRefs: [{name: api-v1, port: 80}]
YAML
```

**Common trap:** `ReplaceFullPath` turns every path into `/`; replacing only the prefix needs `ReplacePrefixMatch`. A header-only match has the path `/`, so the longer `/api` rule wins over it: the `api-v2` rule also needs a match with the header and the prefix `/api`.

---

## Question 5: NetworkPolicy with NotIn (4%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: no-dev, namespace: svc5}
spec:
  podSelector: {}
  policyTypes: [Ingress]
  ingress:
  - from: [{namespaceSelector: {matchExpressions: [{key: env, operator: NotIn, values: [dev]}]}}]
YAML
```

**Common trap:** `matchLabels: {env: qa}` misses namespaces without an env label; `matchExpressions` with `NotIn [dev]` also matches them. Keep `podSelector: {}`: all Pods of `svc5`.

---

## Question 6: Add a CRD version (4%)

> Server: `ssh ckad9999`

```bash
kubectl get crd widgets.app.example.com -o json | jq '.spec.versions[0].storage=false | .spec.versions += [{"name":"v2","served":true,"storage":true,"schema":{"openAPIV3Schema":{"type":"object","properties":{"spec":{"type":"object","properties":{"size":{"type":"integer"},"color":{"type":"string"}}}}}}}]' | kubectl apply -f -
printf 'apiVersion: app.example.com/v2\nkind: Widget\nmetadata: {name: w2, namespace: crd6}\nspec: {size: 3, color: blue}\n' | kubectl apply -f -
```

**Common trap:** exactly one version is the storage version. `v1` must stay `served: true` so `w1` can still be read as v1.

---

## Question 7: RBAC for logs and exec (4%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: {name: debug, namespace: logs7}
rules:
- {apiGroups: [""], resources: [pods, pods/log], verbs: [get, list]}
- {apiGroups: [""], resources: [pods/exec], verbs: [create]}
YAML
kubectl -n logs7 create rolebinding debug --role=debug --serviceaccount=logs7:debugger
```

**Common trap:** `kubectl exec` needs `create` on `pods/exec`; logs need `get` on `pods/log`.

---

## Question 8: Rollout stuck on quota, image and probe (8%)

> Server: `ssh ckad9999`

Faults to find: the Pod quota of 3 leaves no room for `maxSurge: 1`; image tag `nginx:1.27-alpinee`; the readiness probe checks port 8080.

```bash
kubectl -n roll8 describe rs | grep -iE 'quota|failed' | head -3
kubectl -n roll8 patch deploy web --type=json -p '[
 {"op":"replace","path":"/spec/strategy/rollingUpdate","value":{"maxSurge":0,"maxUnavailable":1}},
 {"op":"replace","path":"/spec/template/spec/containers/0/image","value":"nginx:1.27-alpine"},
 {"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/tcpSocket/port","value":80}]'
kubectl -n roll8 rollout status deploy/web --timeout=180s
```

**Common trap:** `kubectl describe rs` of the new ReplicaSet shows `exceeded quota`. The strategy must let an old Pod go first: `maxUnavailable: 1` (or `maxSurge: 0`, or `Recreate`). Do not raise the quota.

---

## Question 9: DaemonSet that runs nowhere (8%)

> Server: `ssh ckad9999`

Faults to find: no toleration for the control-plane taint; `nodeSelector kubernetes.io/os: linuxx`; `hostPort: 9100` is already taken by node-exporter on every node.

```bash
kubectl -n logging9 describe ds log-agent | tail -5
kubectl -n logging9 patch ds log-agent --type=json -p '[
 {"op":"add","path":"/spec/template/spec/tolerations","value":[{"key":"node-role.kubernetes.io/control-plane","operator":"Exists","effect":"NoSchedule"}]},
 {"op":"replace","path":"/spec/template/spec/nodeSelector","value":{"kubernetes.io/os":"linux"}},
 {"op":"remove","path":"/spec/template/spec/containers/0/ports"}]'
kubectl -n logging9 rollout status ds/log-agent --timeout=180s
```

**Common trap:** `kubectl describe ds log-agent` shows nothing scheduled; the host port conflict only appears once the selector matches.

---

## Question 10: NoExecute toleration seconds (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n taint10 patch deploy edge -p '{"spec":{"template":{"spec":{"tolerations":[
  {"key":"node.kubernetes.io/unreachable","operator":"Exists","effect":"NoExecute","tolerationSeconds":60},
  {"key":"node.kubernetes.io/not-ready","operator":"Exists","effect":"NoExecute","tolerationSeconds":60}]}}}}'
kubectl -n taint10 rollout status deploy/edge --timeout=120s
```

**Common trap:** both taints exist: `node.kubernetes.io/unreachable` and `node.kubernetes.io/not-ready`, each with `effect: NoExecute`, `operator: Exists`.

---

## Question 11: subPathExpr per Pod (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n collect11 patch deploy collector --type=json -p '[
 {"op":"add","path":"/spec/template/spec/containers/0/env","value":[{"name":"POD_NAME","valueFrom":{"fieldRef":{"fieldPath":"metadata.name"}}}]},
 {"op":"add","path":"/spec/template/spec/containers/0/volumeMounts/0/subPathExpr","value":"$(POD_NAME)"}]'
kubectl -n collect11 rollout status deploy/collector --timeout=120s
```

**Common trap:** `subPath` is a fixed string; a name per Pod needs `subPathExpr: $(POD_NAME)` with the env from `fieldRef: metadata.name`.

---

## Question 12: dnsConfig of a Pod (4%)

> Server: `ssh ckad9988`

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: resolver, namespace: dns12}
spec:
  dnsPolicy: None
  dnsConfig:
    nameservers: [10.96.0.10]
    searches: [dns12.svc.cluster.local, svc.cluster.local, corp.internal]
    options: [{name: ndots, value: "2"}]
  containers: [{name: c, image: busybox:1.36, command: ["sh", "-c", "exec sleep 86400"]}]
YAML
kubectl -n dns12 wait --for=condition=Ready pod/resolver --timeout=120s
```

**Common trap:** with `dnsPolicy: ClusterFirst` the cluster settings are merged in; only `dnsPolicy: None` uses `dnsConfig` alone.

---

## Question 13: systemReserved (4%)

> Server: `ssh ckad9988`

```bash
node-exec cluster2-worker <<'NODE'
printf 'systemReserved:\n  cpu: 500m\n  memory: 512Mi\n' >> /var/lib/kubelet/config.yaml
systemctl restart kubelet
NODE
sleep 15
```

**Common trap:** allocatable only changes after `systemctl restart kubelet`.

---

## Question 14: kube-controller-manager with three faults (8%)

> Server: `ssh ckad9988`

Faults to find: `--kubeconfig=/etc/kubernetes/controller-manager-old.conf`; `--service-account-private-key-file=/etc/kubernetes/pki/sa-old.key`; image tag `v1.37.80`.

```bash
node-exec cluster2-control-plane <<'NODE'
crictl ps -a --name kube-controller-manager | head -3
grep -E 'kubeconfig|private-key|image:' /etc/kubernetes/manifests/kube-controller-manager.yaml
sed -i 's#controller-manager-old.conf#controller-manager.conf#; s#/pki/sa-old.key#/pki/sa.key#; s#kube-controller-manager:v1.37.80#kube-controller-manager:v1.37.0#' /etc/kubernetes/manifests/kube-controller-manager.yaml
NODE
for i in $(seq 1 40); do kubectl -n rebuild14 get deploy rebuild14 2>/dev/null | grep -q '2/2' && break; sleep 3; done
```

**Common trap:** without the controller-manager new namespaces get no `default` ServiceAccount and Deployments get no ReplicaSets.

---

## Question 15: Install an operator with Kustomize (4%)

> Server: `ssh ckad9999`

```bash
kubectl kustomize /opt/course/15/operator | less        # what the base contains
mkdir -p /opt/course/15/install
cat > /opt/course/15/install/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: tenants15
resources: [../operator]
patches:
- patch: |-
    apiVersion: apps/v1
    kind: Deployment
    metadata: {name: tenant-operator, namespace: operators}
    spec:
      template:
        spec:
          containers:
          - name: operator
            env: [{name: WATCH_NAMESPACE, value: tenants15}]
YAML
kubectl apply -k /opt/course/15/install
kubectl wait --for=condition=Established crd/tenants.ops.example.com
kubectl explain tenant.spec
kubectl apply -f - <<'YAML'
apiVersion: ops.example.com/v1
kind: Tenant
metadata: {name: blue, namespace: tenants15}
spec: {seats: 4}
YAML
kubectl -n tenants15 get configmap tenant-blue
```

**Common trap:** `namespace:` moves the objects (and the ServiceAccount in the ClusterRoleBinding), but it does not touch environment variables. The operator then runs, but still watches namespace `operators` and never creates `tenant-blue`; `kubectl -n tenants15 logs deploy/tenant-operator` shows which namespace it watches.

---

## Question 16: Static Pod with priority and resources (4%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-control-plane <<'NODE'
cat > /etc/kubernetes/manifests/node-guard.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: node-guard, namespace: kube-system}
spec:
  priorityClassName: system-node-critical
  containers:
  - name: guard
    image: busybox:1.36
    command: ["sh", "-c", "exec sleep 86400"]
    resources: {requests: {cpu: 10m, memory: 16Mi}, limits: {memory: 32Mi}}
YAML
for i in $(seq 1 30); do crictl pods --name node-guard --state ready -q | grep -q . && break; sleep 2; done
NODE
```

**Common trap:** a static Pod may use `system-node-critical`. With the API server down, check with `crictl pods`.

---

## Question 17: OOMKilled static Pod (4%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-control-plane <<'NODE'
for i in $(seq 1 30); do c=$(crictl ps -a --name warmup -q | head -1); [ -n "$c" ] && [ "$(crictl inspect $c | jq -r .status.reason)" = OOMKilled ] && break; sleep 2; done
p=$(crictl inspect $c | jq -r '.status.labels["io.kubernetes.pod.name"]')
echo "$p $(crictl inspect $c | jq -r .status.reason)" > /opt/cka/crash.txt; cat /opt/cka/crash.txt
sed -i 's/memory: 8Mi/memory: 64Mi/' /etc/kubernetes/manifests/warmup.yaml
NODE
sleep 20
```

**Common trap:** the Pod name of a static Pod has the node name as suffix: `warmup-cluster3-control-plane`. `crictl inspect` shows `reason: OOMKilled`. Raise the memory limit (any sufficient value); do not remove it and do not change the command.

---

## Question 18: CA expiry dates (4%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-control-plane <<'NODE'
kubeadm certs check-expiration | awk '$1=="ca" || $1=="etcd-ca" {print $1"="$2" "$3" "$4" "$5" "$6}' > /opt/cka/ca-expiry.txt
cat /opt/cka/ca-expiry.txt
NODE
```

**Common trap:** the CA rows are in the second table of `kubeadm certs check-expiration` (CERTIFICATE AUTHORITY).

---

## Question 19: kubelet with three faults (8%)

> Server: `ssh ckad9977`

Faults to find: containerd is stopped and disabled; the kubelet drop-in starts `/usr/local/bin/kubelet`, which does not exist; `cgroupDriver: cgroupfs` while the node uses systemd.

```bash
node-exec cluster3-worker <<'NODE'
journalctl -u kubelet --no-pager -n 5 | tail -3
systemctl enable --now containerd
sed -i 's#^ExecStart=/usr/local/bin/kubelet #ExecStart=/usr/bin/kubelet #' /etc/systemd/system/kubelet.service.d/10-kubeadm.conf
sed -i 's/^cgroupDriver: .*/cgroupDriver: systemd/' /var/lib/kubelet/config.yaml
systemctl daemon-reload; systemctl enable kubelet; systemctl restart kubelet
NODE
sleep 10
```

**Common trap:** after editing `10-kubeadm.conf` run `systemctl daemon-reload`, or systemd keeps the old command. In v1.37 the kubelet takes the cgroup driver from containerd, so the wrong `cgroupDriver` line does not stop it; the task still asks the file to name the driver the node really uses (`systemd`).

---

## Question 20: kube-apiserver with three faults (8%)

> Server: `ssh ckad9977`

Faults to find: `--etcd-cafile` points at a file that does not exist; `--authorization-mode=Node,RBACX`; the liveness probe checks port 6444, so the kubelet kills a running API server.

```bash
node-exec cluster3-control-plane <<'NODE'
crictl ps -a --name kube-apiserver | head -3
crictl logs $(crictl ps -a -q --name kube-apiserver | head -1) 2>&1 | tail -3
sed -i 's#--etcd-cafile=/etc/kubernetes/pki/etcd/ca-old.crt#--etcd-cafile=/etc/kubernetes/pki/etcd/ca.crt#; s#--authorization-mode=Node,RBACX#--authorization-mode=Node,RBAC#; /livenessProbe:/,/port:/s#port: 6444#port: probe-port#' /etc/kubernetes/manifests/kube-apiserver.yaml
NODE
sleep 20; for i in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
# During the outage kube-controller-manager lost its leader lease and sits in CrashLoopBackOff (up to 5 min): restart it now.
kubectl -n kube-system get pods | grep controller-manager
node-exec cluster3-control-plane 'mv /etc/kubernetes/manifests/kube-controller-manager.yaml /root/ && sleep 15 && mv /root/kube-controller-manager.yaml /etc/kubernetes/manifests/'
for i in $(seq 1 40); do kubectl -n kube-system get pod kube-controller-manager-cluster3-control-plane -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null | grep -q true && break; sleep 3; done
kubectl -n stable20 scale deploy stable20 --replicas=2
kubectl -n stable20 rollout status deploy/stable20 --timeout=180s
```

**Common trap:** the liveness fault only shows once the other two are fixed: the API server runs for about a minute, then restarts. Watch `crictl ps -a`. After the API server is back, kube-controller-manager may still be in CrashLoopBackOff (it exits when it loses its leader lease): wait, or move its manifest out of `/etc/kubernetes/manifests` and back to restart it.
