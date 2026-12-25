# CKA-002 Real-Exam Simulation 2 — Answers

16 tasks, 100%, weighted like the CKA curriculum: Troubleshooting 30, Cluster Architecture 25, Services & Networking 20, Workloads & Scheduling 15, Storage 10. Pass mark of the real exam: 66%.

Kubernetes v1.37, clusters built with kubeadm (kind). Every task names its server: run `ssh <server>` first, each server has its own cluster. From a server, `ssh <node-name>` opens a root shell on a node (`cluster1-control-plane`, `cluster1-worker`, `cluster1-worker2`, `cluster2-control-plane`, `cluster2-worker`, `cluster3-control-plane`, `cluster3-worker`). The answers below use `node-exec <node>` for the same thing.

---

## Question 1: Rollback by change cause (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n release rollout history deploy/portal
kubectl -n release rollout undo deploy/portal --to-revision=2
echo 2 > /opt/course/1/revision.txt
kubectl -n release rollout status deploy/portal --timeout=120s
```

**Common trap:** plain `kubectl rollout undo` goes to the previous revision (v1.2). Find the revision with `kubectl rollout history deploy/portal` and use `--to-revision=2`.

---

## Question 2: Topology spread constraints (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n spread patch deploy frontend -p '{"spec":{"template":{"spec":{"topologySpreadConstraints":[{"maxSkew":1,"topologyKey":"kubernetes.io/hostname","whenUnsatisfiable":"DoNotSchedule","nodeTaintsPolicy":"Honor","labelSelector":{"matchLabels":{"app":"frontend"}}}]}}}}'
kubectl -n spread rollout status deploy/frontend --timeout=120s
```

**Common trap:** by default the spread counts the control plane as a domain with 0 Pods (taints are ignored), so with DoNotSchedule the 3rd and 4th Pod stay Pending. Use `nodeTaintsPolicy: Honor` or a node affinity that excludes the control plane.

---

## Question 3: Ingress with TLS (7%)

> Server: `ssh ckad9999`

```bash
kubectl -n shop3 create secret tls shop-tls --cert=/opt/course/3/tls.crt --key=/opt/course/3/tls.key
kubectl apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: shop, namespace: shop3}
spec:
  ingressClassName: nginx
  tls: [{hosts: [shop.example.com], secretName: shop-tls}]
  rules:
  - host: shop.example.com
    http:
      paths:
      - {path: /api, pathType: Prefix, backend: {service: {name: api, port: {number: 8080}}}}
      - {path: /, pathType: Prefix, backend: {service: {name: web, port: {number: 80}}}}
YAML
```

**Common trap:** the Secret must have type `kubernetes.io/tls`: use `kubectl create secret tls`, not `generic`.

---

## Question 4: Default deny and a namespace allow (6%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny, namespace: db4}
spec:
  podSelector: {}
  policyTypes: [Ingress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-app, namespace: db4}
spec:
  podSelector: {matchLabels: {app: db}}
  policyTypes: [Ingress]
  ingress:
  - from: [{namespaceSelector: {matchLabels: {team: app}}}]
    ports: [{protocol: TCP, port: 5432}]
YAML
```

**Common trap:** `podSelector: {matchLabels: {team: app}}` selects Pods in db4 itself. Namespaces are selected with `namespaceSelector`. "On port 5432 only" also needs the `ports:` entry: without it every port is open.

---

## Question 5: PVC with subPath (5%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: logs-pvc, namespace: logs5}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: standard
  resources: {requests: {storage: 64Mi}}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: logger, namespace: logs5}
spec:
  replicas: 1
  selector: {matchLabels: {app: logger}}
  template:
    metadata: {labels: {app: logger}}
    spec:
      volumes: [{name: logs, persistentVolumeClaim: {claimName: logs-pvc}}]
      containers:
      - name: logger
        image: busybox:1.36
        command: ["sh", "-c", "while true; do date >> /var/log/app/app.log; sleep 5; done"]
        volumeMounts: [{name: logs, mountPath: /var/log/app, subPath: app}]
YAML
kubectl -n logs5 rollout status deploy/logger --timeout=120s
```

**Common trap:** `subPath: app` mounts only that sub-directory of the volume; without it the log lands in the volume root.

---

## Question 6: kube-proxy crashes (8%)

> Server: `ssh ckad9999`

```bash
kubectl -n kube-system get pods -l k8s-app=kube-proxy
kubectl -n kube-system logs ds/kube-proxy --tail=3
kubectl -n kube-system get configmap kube-proxy -o json | jq '.data["config.conf"] |= sub("\nmode: [^\n]*"; "\nmode: \"iptables\"")' | kubectl apply -f -
kubectl -n kube-system rollout restart ds/kube-proxy
kubectl -n kube-system rollout status ds/kube-proxy --timeout=120s
```

**Common trap:** Services created before the crash keep working because their iptables rules stay. `kubectl -n kube-system logs ds/kube-proxy` shows the invalid mode in ConfigMap `kube-proxy` (`config.conf`). Restart the DaemonSet after fixing it.

---

## Question 7: DaemonSet on every node (5%)

> Server: `ssh ckad9988`

```bash
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: DaemonSet
metadata: {name: node-agent, namespace: agents7}
spec:
  selector: {matchLabels: {app: node-agent}}
  updateStrategy: {type: RollingUpdate, rollingUpdate: {maxSurge: 1, maxUnavailable: 0}}
  template:
    metadata: {labels: {app: node-agent}}
    spec:
      tolerations: [{key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}]
      containers: [{name: agent, image: busybox:1.36, command: ["sh", "-c", "exec sleep 86400"]}]
YAML
kubectl -n agents7 rollout status ds/node-agent --timeout=120s
```

**Common trap:** control-plane nodes carry the taint `node-role.kubernetes.io/control-plane:NoSchedule`; the DaemonSet needs a toleration for it. The default strategy stops the old Pod first (`maxUnavailable: 1`, `maxSurge: 0`); "new Pod before the old one" is `maxSurge: 1` with `maxUnavailable: 0`.

---

## Question 8: CoreDNS hosts entry (7%)

> Server: `ssh ckad9988`

```bash
kubectl -n kube-system get configmap coredns -o json | jq '.data.Corefile |= sub("    ready\n"; "    ready\n    hosts {\n       10.20.30.40 db.legacy.internal\n       fallthrough\n    }\n")' | kubectl apply -f -
kubectl -n kube-system rollout restart deployment coredns
kubectl -n kube-system rollout status deployment coredns --timeout=120s
```

**Common trap:** a `hosts` block without `fallthrough` answers NXDOMAIN for every other name in its zone (here: all names).

---

## Question 9: Bootstrap token and join command (6%)

> Server: `ssh ckad9988`

```bash
node-exec cluster2-control-plane 'kubeadm token create --ttl 2h --print-join-command > /opt/cka/join.sh; cat /opt/cka/join.sh'
```

**Common trap:** the default token TTL is 24h: use `--ttl 2h`. `--print-join-command` prints the full command with the CA hash.

---

## Question 10: Aggregated ClusterRole (6%)

> Server: `ssh ckad9988`

```bash
kubectl apply -f - <<'YAML'
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata: {name: monitoring-view}
aggregationRule:
  clusterRoleSelectors: [{matchLabels: {rbac.example.com/aggregate-to-monitoring: "true"}}]
rules: []
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata: {name: pod-view, labels: {rbac.example.com/aggregate-to-monitoring: "true"}}
rules: [{apiGroups: [""], resources: [pods], verbs: [get, list, watch]}]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata: {name: node-view, labels: {rbac.example.com/aggregate-to-monitoring: "true"}}
rules: [{apiGroups: [""], resources: [nodes], verbs: [get, list]}]
YAML
kubectl create clusterrolebinding prom-view --clusterrole=monitoring-view --serviceaccount=monitoring2:prom
```

**Common trap:** the aggregation label value must be exactly `"true"`. The aggregated ClusterRole keeps `rules: []`, the controller fills it.

---

## Question 11: kubelet maxPods (7%)

> Server: `ssh ckad9988`

```bash
node-exec cluster2-worker <<'NODE'
grep -q '^maxPods:' /var/lib/kubelet/config.yaml && sed -i 's/^maxPods:.*/maxPods: 50/' /var/lib/kubelet/config.yaml || echo 'maxPods: 50' >> /var/lib/kubelet/config.yaml
systemctl restart kubelet
NODE
for i in $(seq 1 20); do [ "$(kubectl get node cluster2-worker -o jsonpath='{.status.capacity.pods}')" = 50 ] && break; sleep 3; done
```

**Common trap:** `maxPods` goes into `/var/lib/kubelet/config.yaml` and needs `systemctl restart kubelet` to take effect.

---

## Question 12: Logs of the failing container (7%)

> Server: `ssh ckad9988`

```bash
for i in $(seq 1 30); do kubectl -n etl12 logs deploy/etl -c transform 2>/dev/null | grep -q ERROR && break; sleep 2; done
kubectl -n etl12 logs deploy/etl -c transform | grep ERROR > /opt/course/12/error.txt
cat /opt/course/12/error.txt
kubectl -n etl12 set env deploy/etl -c transform INPUT=/data/in.csv
kubectl -n etl12 rollout status deploy/etl --timeout=120s
```

**Common trap:** `kubectl logs` without `-c` shows the first container (`fetch`). The failing container is `transform`; its message names the file that does exist.

---

## Question 13: Reuse a Released PV (5%)

> Server: `ssh ckad9977`

```bash
kubectl get pv archive-pv
kubectl patch pv archive-pv --type=json -p '[{"op":"remove","path":"/spec/claimRef"}]'
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: restore, namespace: archive13}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: manual
  volumeName: archive-pv
  resources: {requests: {storage: 1Gi}}
YAML
```

**Common trap:** a Released PV keeps `spec.claimRef` to the deleted claim. Remove the claimRef, do not delete and recreate the PV.

---

## Question 14: NodePort range of the API server (6%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-control-plane "sed -i 's#    - --service-cluster-ip-range#    - --service-node-port-range=30000-33000\n    - --service-cluster-ip-range#' /etc/kubernetes/manifests/kube-apiserver.yaml"
sleep 20; for i in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
kubectl -n ports14 create service nodeport wide --tcp=80:80 --node-port=32900
```

**Common trap:** 32900 is outside the default range 30000-32767, so the Service is rejected until `--service-node-port-range=30000-33000` is set and the API server has restarted.

---

## Question 15: containerd stopped (7%)

> Server: `ssh ckad9977`

```bash
node-exec cluster3-worker 'journalctl -u kubelet --no-pager -n 3; systemctl enable --now containerd; systemctl restart kubelet'
for i in $(seq 1 30); do kubectl get node cluster3-worker | grep -qw Ready && break; sleep 3; done
```

**Common trap:** `systemctl start containerd` fixes it until the next reboot: use `systemctl enable --now containerd`.

---

## Question 16: kube-scheduler with a wrong image (8%)

> Server: `ssh ckad9977`

```bash
kubectl -n kube-system get pods | grep scheduler
kubectl -n kube-system describe pod kube-scheduler-cluster3-control-plane | grep -iE 'image|failed' | head -5
node-exec cluster3-control-plane "sed -i 's#kube-scheduler:v1.37.80#kube-scheduler:v1.37.0#' /etc/kubernetes/manifests/kube-scheduler.yaml"
for i in $(seq 1 40); do kubectl -n pending16 get deploy pending-app 2>/dev/null | grep -q '2/2' && break; sleep 3; done
```

**Common trap:** `kubectl -n kube-system describe pod kube-scheduler-cluster3-control-plane` shows `ErrImagePull` for tag `v1.37.80`. Fix the static Pod manifest on the node.
