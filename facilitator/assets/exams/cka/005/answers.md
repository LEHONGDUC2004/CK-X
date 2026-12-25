# CKA-005 Real-Exam Simulation 5 — Answers

20 tasks, 100%, harder than the real exam: 15 tasks of 4% and 5 multi-fault troubleshooting tasks of 8% (40%). Every fault is graded on its own. Pass mark of the real exam: 66%.

Kubernetes v1.37, clusters built with kubeadm (kind). Every task names its server: run `ssh <server>` first, each server has its own cluster. From a server, `ssh <node-name>` opens a root shell on a node (`cluster1-control-plane`, `cluster1-worker`, `cluster1-worker2`, `cluster2-control-plane`, `cluster2-worker`, `cluster3-control-plane`, `cluster3-worker`). The answers below use `node-exec <node>` for the same thing.

---

## Question 1: Required anti-affinity, preferred zone (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n ha1 patch deploy web-ha -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":0,"maxUnavailable":1}},"template":{"spec":{"affinity":{
  "podAntiAffinity":{"requiredDuringSchedulingIgnoredDuringExecution":[{"topologyKey":"kubernetes.io/hostname","labelSelector":{"matchLabels":{"app":"web-ha"}}}]},
  "nodeAffinity":{"preferredDuringSchedulingIgnoredDuringExecution":[{"weight":50,"preference":{"matchExpressions":[{"key":"zone","operator":"In","values":["a"]}]}}]}}}}}}'
kubectl -n ha1 rollout status deploy/web-ha --timeout=120s
```

**Common trap:** "never" needs `required...` anti-affinity with `topologyKey: kubernetes.io/hostname`. With 2 replicas on 2 workers the rolling update then hangs: the surge Pod finds no free node. Set `maxSurge: 0` (or scale down and up).

---

## Question 2: Quota needs limits (4%)

> Server: `ssh ckad9999`

```bash
for i in $(seq 1 20); do kubectl -n team2 get events --field-selector reason=FailedCreate -o jsonpath='{.items[0].message}' | grep -q . && break; sleep 2; done
kubectl -n team2 get events --field-selector reason=FailedCreate -o jsonpath='{.items[0].message}' > /opt/course/2/reason.txt
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: LimitRange
metadata: {name: mem-defaults, namespace: team2}
spec:
  limits: [{type: Container, default: {memory: 128Mi}, defaultRequest: {memory: 64Mi}}]
YAML
kubectl -n team2 rollout restart deploy/burst
for i in $(seq 1 30); do [ "$(kubectl -n team2 get deploy burst -o jsonpath='{.status.availableReplicas}')" = 3 ] && break; sleep 3; done
```

**Common trap:** with a quota on `limits.memory`, Pods without memory limits are rejected (`must specify limits.memory`). The ReplicaSet events show it. A LimitRange adds defaults without changing the containers; restart the rollout so the ReplicaSet does not sit in back-off.

---

## Question 3: StorageClass allowedTopologies (4%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: {name: worker1-only}
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
allowedTopologies:
- matchLabelExpressions: [{key: kubernetes.io/hostname, values: [cluster1-worker]}]
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: pinned, namespace: topo3}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: worker1-only
  resources: {requests: {storage: 32Mi}}
---
apiVersion: v1
kind: Pod
metadata: {name: pinned, namespace: topo3}
spec:
  volumes: [{name: data, persistentVolumeClaim: {claimName: pinned}}]
  containers: [{name: c, image: busybox:1.36, command: ["sh", "-c", "exec sleep 86400"], volumeMounts: [{name: data, mountPath: /data}]}]
YAML
kubectl -n topo3 wait --for=condition=Ready pod/pinned --timeout=120s
```

**Common trap:** the Pod must not pin itself: `allowedTopologies` on the class plus `WaitForFirstConsumer` makes the scheduler pick cluster1-worker.

---

## Question 4: Gateway HTTPS with redirect (4%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: edge, namespace: gw4}
spec:
  gatewayClassName: nginx
  listeners:
  - {name: http, protocol: HTTP, port: 80, hostname: secure.example.com}
  - name: https
    protocol: HTTPS
    port: 443
    hostname: secure.example.com
    tls: {mode: Terminate, certificateRefs: [{name: web-tls}]}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: redirect, namespace: gw4}
spec:
  parentRefs: [{name: edge, sectionName: http}]
  rules:
  - filters: [{type: RequestRedirect, requestRedirect: {scheme: https, statusCode: 301}}]
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: app, namespace: gw4}
spec:
  parentRefs: [{name: edge, sectionName: https}]
  rules:
  - backendRefs: [{name: web, port: 80}]
YAML
```

**Common trap:** each HTTPRoute needs `sectionName` in `parentRefs` to attach to one listener; without it the route attaches to both.

---

## Question 5: NetworkPolicy ipBlock except (4%)

> Server: `ssh ckad9999`

```bash
IP=$(kubectl -n cloud5 get pod metadata -o jsonpath='{.status.podIP}')
kubectl apply -f - <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: no-metadata, namespace: crawl5}
spec:
  podSelector: {}
  policyTypes: [Egress]
  egress:
  - to: [{ipBlock: {cidr: 0.0.0.0/0, except: [$IP/32]}}]
YAML
```

**Common trap:** `0.0.0.0/0` alone allows everything: put the metadata Pod IP in `except` as `/32`. A policy with no egress rule, or one that only lists the Pod network, cuts off other addresses.

---

## Question 6: Merge kubeconfigs (4%)

> Server: `ssh ckad9999`

```bash
K=/opt/course/6/merged.kubeconfig
KUBECONFIG=${KUBECONFIG:-/home/candidate/.kube/kubeconfig}:/opt/course/6/staging.kubeconfig kubectl config view --flatten > $K
kubectl --kubeconfig $K config rename-context staging ops@staging
kubectl --kubeconfig $K config set-context ops@staging --namespace=ops
kubectl --kubeconfig $K config use-context ops@staging
kubectl --kubeconfig $K config get-contexts
```

**Common trap:** `KUBECONFIG=a:b kubectl config view --flatten` merges and embeds the credentials; then rename the context and set its namespace.

---

## Question 7: ClusterRole without Secrets (4%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata: {name: auditor}
rules:
- {apiGroups: [""], resources: [pods, services, configmaps, nodes], verbs: [get, list, watch]}
- {apiGroups: [apps], resources: [deployments], verbs: [get, list, watch]}
YAML
kubectl create clusterrolebinding auditors --clusterrole=auditor --group=auditors
```

**Common trap:** RBAC has no deny: a wildcard `resources: ["*"]` includes Secrets. List the resources and the `apps` API group for Deployments.

---

## Question 8: NodePort Service with three faults (8%)

> Server: `ssh ckad9999`

Faults to find: the Service selects `app: shop-web`; its targetPort is 8080 while nginx listens on 80; the readiness probe checks `/healthz`, which returns 404 (the app answers `/` and `/ready`).

```bash
kubectl -n shop8 get svc,ep,pods -o wide
kubectl -n shop8 patch svc shop --type=json -p '[{"op":"replace","path":"/spec/selector","value":{"app":"shop"}},{"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
kubectl -n shop8 patch deploy shop --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/ready"}]'
kubectl -n shop8 rollout status deploy/shop --timeout=120s
```

**Common trap:** do not remove the probe or add `/healthz` to the ConfigMap (the application must stay as it is): point the probe at a path the app already answers. Check `kubectl get ep shop -n shop8` after each fix.

---

## Question 9: Deployment that creates no Pods (8%)

> Server: `ssh ckad9999`

Faults to find: PriorityClass `reports-high` does not exist (ReplicaSet `FailedCreate`); `nodeSelector: kubernetes.io/os: windows` matches no node; image tag `nginx:1.25-alpin`.

```bash
kubectl -n reports9 describe rs -l app=reports | grep -A3 Events
kubectl create priorityclass reports-high --value=100000
kubectl -n reports9 patch deploy reports --type=json -p '[{"op":"remove","path":"/spec/template/spec/nodeSelector"},{"op":"replace","path":"/spec/template/spec/containers/0/image","value":"nginx:1.25-alpine"}]'
kubectl -n reports9 rollout status deploy/reports --timeout=120s
```

**Common trap:** the first fault only shows in the ReplicaSet events, not on a Pod, because no Pod exists.

---

## Question 10: Static Pod to Deployment (4%)

> Server: `ssh ckad9988`

```bash
node-exec cluster2-control-plane 'cat /etc/kubernetes/manifests/legacy.yaml; mv /etc/kubernetes/manifests/legacy.yaml /root/legacy.yaml'
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: legacy, namespace: default}
spec:
  replicas: 1
  selector: {matchLabels: {app: legacy}}
  template:
    metadata: {labels: {app: legacy, tier: old}}
    spec:
      containers:
      - name: legacy
        image: busybox:1.36
        command: ["sh", "-c", "echo mode=$MODE; exec sleep 86400"]
        env: [{name: MODE, value: compat}]
YAML
kubectl rollout status deploy/legacy --timeout=120s
for i in $(seq 1 20); do kubectl get pod legacy-cluster2-control-plane >/dev/null 2>&1 || break; sleep 3; done
```

**Common trap:** deleting the mirror Pod with kubectl does nothing: the kubelet recreates it from `/etc/kubernetes/manifests/legacy.yaml`. Move the manifest away.

---

## Question 11: Reclaim policy of existing PVs (4%)

> Server: `ssh ckad9988`

```bash
for pv in $(kubectl get pv -o json | jq -r '.items[] | select(.spec.claimRef.namespace=="prod11") | .metadata.name'); do
  kubectl patch pv $pv -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
done
kubectl get pv
```

**Common trap:** dynamically provisioned PVs get `Delete` from the StorageClass; patch each PV of prod11 (`.spec.claimRef.namespace`), not all PVs.

---

## Question 12: Allow a metrics port (4%)

> Server: `ssh ckad9988`

```bash
kubectl apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-monitoring, namespace: apps12}
spec:
  podSelector: {}
  policyTypes: [Ingress]
  ingress:
  - from: [{namespaceSelector: {matchLabels: {purpose: monitoring}}}]
    ports: [{protocol: TCP, port: 9100}]
YAML
```

**Common trap:** without `ports` the rule opens every port. NetworkPolicies add up, so `default-deny` can stay.

---

## Question 13: kubelet hard eviction (4%)

> Server: `ssh ckad9988`

```bash
node-exec cluster2-worker <<'NODE'
printf 'evictionHard:\n  memory.available: "200Mi"\n  nodefs.available: "10%%"\n' >> /var/lib/kubelet/config.yaml
systemctl restart kubelet
NODE
sleep 10
```

**Common trap:** the change only applies after `systemctl restart kubelet`. Check the running values with `kubectl get --raw /api/v1/nodes/cluster2-worker/proxy/configz`.

---

## Question 14: Cluster DNS with three faults (8%)

> Server: `ssh ckad9988`

Faults to find: Service `kube-dns` selects `k8s-app: kube-dns-v2`; NetworkPolicy `dns-lockdown` allows only Pods of kube-system; CoreDNS has a memory limit of 6Mi and is OOMKilled.

```bash
kubectl -n kube-system get svc kube-dns -o wide; kubectl -n kube-system get ep kube-dns; kubectl -n kube-system get pods -l k8s-app=kube-dns
kubectl -n kube-system patch svc kube-dns -p '{"spec":{"selector":{"k8s-app":"kube-dns"}}}' --type=merge
kubectl -n kube-system patch svc kube-dns --type=json -p '[{"op":"replace","path":"/spec/selector","value":{"k8s-app":"kube-dns"}}]'
kubectl -n kube-system patch networkpolicy dns-lockdown --type=json -p '[{"op":"replace","path":"/spec/ingress/0/from","value":[{"namespaceSelector":{}}]}]'
kubectl -n kube-system patch deploy coredns --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/resources","value":{"limits":{"memory":"170Mi"},"requests":{"cpu":"100m","memory":"70Mi"}}}]'
kubectl -n kube-system rollout status deploy/coredns --timeout=120s
```

**Common trap:** deleting `dns-lockdown` only works around the problem, which the task forbids: keep it and let `namespaceSelector: {}` reach port 53 (UDP and TCP).

---

## Question 15: Repair a Helm release (4%)

> Server: `ssh ckad9988`

```bash
helm history exporter -n metrics15                       # revision 2 is the failed upgrade
helm get values exporter -n metrics15 --revision 1       # replicaCount 3, config.level debug
helm rollback exporter 1 -n metrics15
helm upgrade exporter /opt/course/15/exporter -n metrics15 --reuse-values --set config.interval=15s
helm get values exporter -n metrics15
kubectl -n metrics15 rollout status deploy/exporter
```

**Common trap:** `helm upgrade ... --set config.interval=15s` without `--reuse-values` falls back to the chart defaults, so `replicaCount` and `config.level` are lost. Only correcting the image tag is not enough either: the failed upgrade also changed `config.level`.

---

## Question 16: Static Pod with a read-only hostPath (4%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-control-plane <<'NODE'
cat > /etc/kubernetes/manifests/log-reader.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: log-reader, namespace: kube-system}
spec:
  volumes: [{name: logs, hostPath: {path: /var/log, type: Directory}}]
  containers:
  - name: reader
    image: busybox:1.36
    command: ["sh", "-c", "exec sleep 86400"]
    volumeMounts: [{name: logs, mountPath: /host-log, readOnly: true}]
YAML
for i in $(seq 1 30); do crictl pods --name log-reader --state ready -q | grep -q . && break; sleep 2; done
NODE
```

**Common trap:** `readOnly: true` belongs to the `volumeMount`. With the API server down, check with `crictl pods` and `crictl inspect`.

---

## Question 17: Service and Pod CIDR (4%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-control-plane <<'NODE'
s=$(grep -o -- '--service-cluster-ip-range=[^ ]*' /etc/kubernetes/manifests/kube-apiserver.yaml | cut -d= -f2)
p=$(grep -o -- '--cluster-cidr=[^ ]*' /etc/kubernetes/manifests/kube-controller-manager.yaml | cut -d= -f2)
printf 'service=%s\npod=%s\n' "$s" "$p" > /opt/cka/cidrs.txt; cat /opt/cka/cidrs.txt
NODE
```

**Common trap:** the Service CIDR is `--service-cluster-ip-range` of kube-apiserver, the Pod CIDR `--cluster-cidr` of kube-controller-manager (10.244.0.0/16), not the Service range.

---

## Question 18: Find a container with crictl (4%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-control-plane <<'NODE'
for c in $(crictl ps -q); do crictl inspect $c | jq -e '.info.runtimeSpec.process.args | join(" ") == "sleep 4242"' >/dev/null && id=$c; done
pod=$(crictl inspect $id | jq -r '.status.labels["io.kubernetes.pod.name"]')
echo "${id:0:13} $pod" > /opt/cka/sleeper.txt; cat /opt/cka/sleeper.txt
grep -l 4242 /etc/kubernetes/manifests/* | xargs -I{} mv {} /root/
NODE
```

**Common trap:** `crictl stop` only restarts it: it is a static Pod (`/etc/kubernetes/manifests/maintenance.yaml`), so move the manifest away.

---

## Question 19: kubelet with three faults (8%)

> Server: `ssh ckad9977`

Faults to find: the kubelet service is disabled and stopped; `clientCAFile` points at `/etc/kubernetes/pki/ca-old.crt`; `/etc/kubernetes/kubelet.conf` uses port 6444.

```bash
node-exec cluster3-worker <<'NODE'
systemctl status kubelet --no-pager | head -3
journalctl -u kubelet --no-pager -n 5 | tail -3
sed -i 's#/etc/kubernetes/pki/ca-old.crt#/etc/kubernetes/pki/ca.crt#' /var/lib/kubelet/config.yaml
sed -i 's#\(server: https://cluster3-control-plane\):6444#\1:6443#' /etc/kubernetes/kubelet.conf
systemctl enable --now kubelet; systemctl restart kubelet
NODE
sleep 10
```

**Common trap:** `journalctl -u kubelet` shows one error at a time; fix, restart, read again.

---

## Question 20: API server down (8%)

> Server: `ssh ckad9977`

Faults to find: `--etcd-servers` uses the peer port 2380; `--tls-cert-file` points at a file that does not exist; kube-scheduler uses `--kubeconfig=/etc/kubernetes/scheduler-old.conf`.

```bash
node-exec cluster3-control-plane <<'NODE'
crictl ps -a --name kube-apiserver | head -3
crictl logs $(crictl ps -a -q --name kube-apiserver | head -1) 2>&1 | tail -3
sed -i 's#--etcd-servers=https://127.0.0.1:2380#--etcd-servers=https://127.0.0.1:2379#; s#--tls-cert-file=/etc/kubernetes/pki/apiserver-new.crt#--tls-cert-file=/etc/kubernetes/pki/apiserver.crt#' /etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's#--kubeconfig=/etc/kubernetes/scheduler-old.conf#--kubeconfig=/etc/kubernetes/scheduler.conf#' /etc/kubernetes/manifests/kube-scheduler.yaml
NODE
sleep 20; for i in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
# During the outage kube-controller-manager lost its leader lease and sits in CrashLoopBackOff (up to 5 min): restart it now.
kubectl -n kube-system get pods | grep controller-manager
node-exec cluster3-control-plane 'mv /etc/kubernetes/manifests/kube-controller-manager.yaml /root/ && sleep 15 && mv /root/kube-controller-manager.yaml /etc/kubernetes/manifests/'
for i in $(seq 1 40); do kubectl -n kube-system get pod kube-controller-manager-cluster3-control-plane -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null | grep -q true && break; sleep 3; done
kubectl -n canary20 scale deploy canary20 --replicas=2
kubectl -n canary20 rollout status deploy/canary20 --timeout=180s
```

**Common trap:** with the API server down, use `crictl ps -a` and `crictl logs` on the node. All control plane components must run again, so check each of them. The scheduler fault only shows once the API server runs: scaled Pods stay Pending. After the API server is back, kube-controller-manager may still be in CrashLoopBackOff (it exits when it loses its leader lease): wait, or move its manifest out of `/etc/kubernetes/manifests` and back to restart it.
