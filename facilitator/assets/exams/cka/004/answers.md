# CKA 2026 Simulation A — Solutions

Kubernetes **v1.37**, clusters built with **kubeadm** (kind). Each server is bound to one cluster:

| Server | Cluster | Nodes |
|---|---|---|
| `ssh ckad9999` | cluster1 | `cluster1-control-plane`, `cluster1-worker`, `cluster1-worker2` |
| `ssh ckad9988` | cluster2 | `cluster2-control-plane`, `cluster2-worker` |
| `ssh ckad9977` | cluster3 | `cluster3-control-plane`, `cluster3-worker` |

From a server, `ssh <node-name>` opens a root shell on that node (`ssh controlplane` / `ssh node01` are aliases). `sudo -i` works as on the real exam. On control-plane nodes `kubectl` is configured for root.

---

## Question 1: HPA (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n autoscale autoscale deployment apache-server --name apache-server --cpu=50% --min=1 --max=4
kubectl -n autoscale edit hpa apache-server
```

Add the behaviour block (or write the whole manifest):

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: apache-server
  namespace: autoscale
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: apache-server
  minReplicas: 1
  maxReplicas: 4
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 50
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 30
```

**Common trap:** `kubectl autoscale` cannot set the scale-down window; add `behavior.scaleDown.stabilizationWindowSeconds: 30` to the HPA afterwards.

---

## Question 2: Argo CD with Helm (6%)

> Server: `ssh ckad9999`

```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
helm show values argo/argo-cd --version 7.7.3 | grep -A3 '^crds:'     # key is crds.install
helm template argocd argo/argo-cd --version 7.7.3 -n argocd --set crds.install=false > /home/candidate/argo-helm.yaml
helm install argocd argo/argo-cd --version 7.7.3 -n argocd --set crds.install=false
```

**Common trap:** `--skip-crds` only skips the chart's `crds/` folder; this chart installs CRDs from templates, so the value `crds.install=false` is needed for both `helm template` and `helm install`.

---

## Question 3: Divide node resources (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n relative-fawn scale deploy wordpress --replicas=0
kubectl describe node cluster1-worker2 | grep -A7 Allocatable
```

Example: allocatable `cpu: 10`, `memory: 16Gi` → 85% / 3 ≈ `cpu: 2800m`, `memory: 4600Mi` per Pod (adapt to your node's numbers).

```bash
kubectl -n relative-fawn edit deploy wordpress
# set the SAME requests on initContainers[0] and containers[0]:
#   resources:
#     requests:
#       cpu: 2800m
#       memory: 4600Mi
kubectl -n relative-fawn scale deploy wordpress --replicas=3
kubectl -n relative-fawn get pods -o wide
```

An init container's requests count against scheduling just like the main container (effective request = max(init, sum(containers))), so both must be fixed.

**Common trap:** the init container counts too (effective request = max(init, sum of containers)): give it the same requests, and scale to 0 first or the old Pods block the node.

---

## Question 4: PriorityClass (4%)

> Server: `ssh ckad9999`

```bash
kubectl get priorityclass          # ignore system-* classes; highest user-defined is user-critical = 1000000
kubectl create priorityclass high-priority --value=999999 --description="high priority user workloads"
kubectl -n priority patch deploy busybox-logger -p '{"spec":{"template":{"spec":{"priorityClassName":"high-priority"}}}}'
kubectl -n priority rollout status deploy busybox-logger
```

**Common trap:** `system-*` PriorityClasses are not user-defined: take the highest of the others and subtract exactly 1.

---

## Question 5: Ingress → Gateway API (8%)

> Server: `ssh ckad9999`

```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: web-gateway
  namespace: gw-migrate
spec:
  gatewayClassName: nginx
  listeners:
  - name: https
    protocol: HTTPS
    port: 443
    hostname: gateway.web.k8s.local
    tls:
      mode: Terminate
      certificateRefs:
      - kind: Secret
        name: web-tls
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: web-route
  namespace: gw-migrate
spec:
  parentRefs:
  - name: web-gateway
  hostnames:
  - gateway.web.k8s.local
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: web
      port: 80
```

```bash
kubectl apply -f gateway.yaml
kubectl -n gw-migrate delete ingress web
```

**Common trap:** the HTTPS listener needs `tls.certificateRefs` with the Secret; the HTTPRoute attaches with `parentRefs` and keeps the hostname of the Ingress.

---

## Question 6: Least-permissive NetworkPolicy (6%)

> Server: `ssh ckad9999`

- `network-policy-1.yaml`: any Pod from **any** namespace → too open
- `network-policy-2.yaml`: every Pod of namespaces labelled `team=web` **or** `team=ops` → too open
- `network-policy-3.yaml`: only Pods `app=frontend` **in** namespace `frontend` (namespaceSelector and podSelector in the same `from` item = AND), port 80 → least permissive

```bash
kubectl apply -f /home/candidate/netpol/network-policy-3.yaml
kubectl -n frontend exec deploy/frontend -- wget -qO- -T2 backend.backend
```

**Common trap:** a `from` item with both `namespaceSelector` and `podSelector` is AND; two items are OR. Apply exactly one file.

---

## Question 7: Sidecar for logs (7%)

> Server: `ssh ckad9999`

```bash
kubectl edit deploy synergy-leverager
```

```yaml
    spec:
      containers:
      - name: synergy-leverager
        # ...unchanged...
        volumeMounts:
        - name: log
          mountPath: /var/log
      - name: sidecar
        image: busybox:stable
        command: ["/bin/sh", "-c", "tail -n+1 -f /var/log/synergy-leverager.log"]
        volumeMounts:
        - name: log
          mountPath: /var/log
      volumes:
      - name: log
        emptyDir: {}
```

A native sidecar (`initContainers` entry with `restartPolicy: Always`) is accepted as well.

```bash
kubectl logs deploy/synergy-leverager -c sidecar
```

**Common trap:** the sidecar needs the same volume mounted at `/var/log`; mounting it at a different path shows an empty file.

---

## Question 8: Default StorageClass (5%)

> Server: `ssh ckad9999`

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: local-fast
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: rancher.io/local-path
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
```

```bash
kubectl apply -f sc.yaml
kubectl patch sc standard -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
kubectl get sc
```

**Common trap:** two default StorageClasses are allowed but ambiguous: set the old one's `is-default-class` annotation to `"false"`.

---

## Question 9: Reuse a retained PV (5%)

> Server: `ssh ckad9999`

The PV has `storageClassName: ""`. A PVC without `storageClassName` gets the **default** class and never binds to it, so set it explicitly:

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: mariadb
  namespace: mariadb
spec:
  storageClassName: ""
  volumeName: mariadb-pv        # optional, makes the binding explicit
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 250Mi
```

```bash
kubectl apply -f pvc.yaml
sed -i 's/claimName: ""/claimName: mariadb/' /home/candidate/mariadb-deploy.yaml
kubectl apply -f /home/candidate/mariadb-deploy.yaml
kubectl -n mariadb get pvc,pods
```

**Common trap:** the PVC must match the PV: same StorageClass (or `""`), access mode and a request not larger than the PV; `volumeName: mariadb-pv` binds it directly.

---

## Question 10: CRDs (4%)

> Server: `ssh ckad9999`

```bash
kubectl get crd | grep cert-manager > /home/candidate/resources.yaml     # keep the header line too if you like:
kubectl get crd | awk 'NR==1 || /cert-manager/' > /home/candidate/resources.yaml
kubectl explain certificate.spec.subject > /home/candidate/subject.yaml
```

With or without the header line: both are accepted.

**Common trap:** `-o name` or `-o yaml` instead of the default table, or the CRDs of other products (Argo CD, Gateway API) left in the list.

---

## Question 11: ConfigMap TLS + immutable (3%)

> Server: `ssh ckad9999`

```bash
kubectl -n nginx-static edit cm nginx-config
#   ssl_protocols TLSv1.2 TLSv1.3;
#   and add at top level:  immutable: true
kubectl -n nginx-static rollout restart deploy nginx-static     # subPath mounts never refresh
kubectl -n nginx-static get svc nginx-static
ssh cluster1-worker curl -k --tls-max 1.2 https://<ClusterIP>
```

**Common trap:** an immutable ConfigMap cannot be edited again: change the content first, then set `immutable: true`, then `rollout restart`.

---

## Question 12: NodePort (6%)

> Server: `ssh ckad9999`

```bash
kubectl -n relative patch deploy nodeport-deployment --type=json -p \
 '[{"op":"add","path":"/spec/template/spec/containers/0/ports","value":[{"name":"http","containerPort":80,"protocol":"TCP"}]}]'
```

```yaml
apiVersion: v1
kind: Service
metadata:
  name: nodeport-service
  namespace: relative
spec:
  type: NodePort
  selector:
    app: nodeport-deployment
  ports:
  - port: 80
    targetPort: http
    nodePort: 30080
    protocol: TCP
```

**Common trap:** the Service targetPort may use the container port name `http`; `nodePort: 30080` must be set explicitly.

---

## Question 13: Broken kubelet (9%)

> Server: `ssh ckad9988`

```bash
ssh cluster2-worker
systemctl status kubelet            # inactive, disabled
journalctl -u kubelet -n 30         # after a start: "failed to load kubelet config file ... kubelet-config.yaml"
systemctl cat kubelet               # drop-in 10-kubeadm.conf points to a non-existing config file
sed -i 's|kubelet-config.yaml|config.yaml|' /etc/systemd/system/kubelet.service.d/10-kubeadm.conf
systemctl daemon-reload
systemctl enable --now kubelet
exit
kubectl get nodes
```

**Common trap:** `systemctl start kubelet` alone fails because the drop-in points at a config file that does not exist; fix `10-kubeadm.conf`, `daemon-reload`, then `enable --now`.

---

## Question 14: Broken kube-scheduler (9%)

> Server: `ssh ckad9988`

```bash
kubectl -n kube-system get pods            # kube-scheduler-cluster2-control-plane CrashLoopBackOff
ssh cluster2-control-plane
crictl ps -a | grep scheduler; crictl logs <id>     # stat /etc/kubernetes/kube-scheduler.conf: no such file
vim /etc/kubernetes/manifests/kube-scheduler.yaml  # --kubeconfig=/etc/kubernetes/scheduler.conf
```

**Common trap:** the scheduler manifest refers to a kubeconfig that does not exist; fix the static Pod manifest on the control plane node, the kubelet restarts the Pod.

---

## Question 15: etcd backup & restore (5%)

> Server: `ssh ckad9988`

```bash
ssh cluster2-control-plane
export ETCDCTL_API=3
etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /opt/cka/backup/etcd-snapshot.db

# Stop the API server and the controllers first: a kube-apiserver that keeps running through the
# restore keeps serving the newer data from its cache, and the controllers keep acting on it
# (lists and gets disagree, Deployments never update). The kubelet stops a static Pod as soon as
# its manifest leaves /etc/kubernetes/manifests.
mkdir -p /root/manifests-stopped
mv /etc/kubernetes/manifests/kube-apiserver.yaml \
   /etc/kubernetes/manifests/kube-controller-manager.yaml \
   /etc/kubernetes/manifests/kube-scheduler.yaml /root/manifests-stopped/
watch crictl ps        # wait until kube-apiserver, kube-controller-manager and kube-scheduler are gone

etcdutl snapshot restore /opt/cka/backup/etcd-snapshot-previous.db --data-dir /var/lib/etcd-restore

vim /etc/kubernetes/manifests/etcd.yaml
#   volumes:
#   - hostPath:
#       path: /var/lib/etcd-restore      # was /var/lib/etcd
#       type: DirectoryOrCreate
#     name: etcd-data
# (keep --data-dir=/var/lib/etcd and the mountPath: only the host directory changes)
watch crictl ps        # wait until the new etcd container is Running

# Start the control plane again on the restored data
mv /root/manifests-stopped/*.yaml /etc/kubernetes/manifests/
exit

kubectl get ns etcd-restore-marker     # the API server needs about a minute to come back
kubectl -n kube-system get pods        # wait until the control plane Pods are Running

# Restart every kubelet last: a kubelet that stopped a Pod when the restored data showed it
# unscheduled refuses to start that Pod (same UID) again until it restarts, so it stays Pending
ssh cluster2-control-plane systemctl restart kubelet
ssh cluster2-worker systemctl restart kubelet
kubectl -n scheduling get deploy web   # workloads converge again (2/2 once Q14 is solved)
```

**Common trap:** restore with `etcdutl snapshot restore --data-dir /var/lib/etcd-restore`, then change the `hostPath` of the etcd data volume in the static Pod manifest, not only the flag.

---

## Question 16: Install a CNI (6%)

> Server: `ssh ckad9977`

Flannel does not enforce NetworkPolicies → Calico.

```bash
# Since Calico 3.30 the operator CRDs ship in their own manifest: install them first
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/operator-crds.yaml
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/tigera-operator.yaml
curl -sLO https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/custom-resources.yaml
sed -i 's|cidr: 192.168.0.0/16|cidr: 10.244.0.0/16|' custom-resources.yaml
# The operator's CRDs need a few seconds to be established; creating the CRs
# too early fails with "could not find the requested resource" — just re-run.
kubectl wait --for=condition=established --timeout=60s crd/installations.operator.tigera.io crd/apiservers.operator.tigera.io crd/goldmanes.operator.tigera.io crd/whiskers.operator.tigera.io
kubectl create -f custom-resources.yaml
watch kubectl get pods -n calico-system
kubectl get nodes
```

(`kubectl create`, not `apply`: the operator CRDs are too large for client-side apply annotations.)

**Common trap:** Flannel does not enforce NetworkPolicies; Calico does. Set the Calico IP pool to the Pod CIDR `10.244.0.0/16`.

---

## Question 17: Prepare a node for the container runtime (4%)

> Server: `ssh ckad9977`

```bash
ssh cluster3-worker
dpkg -i /opt/cka/cri-shim_0.3.9_all.deb
systemctl enable --now cri-shim
systemctl status cri-shim --no-pager
cat > /etc/sysctl.d/99-kubernetes-cri.conf <<'EOF'
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
EOF
sysctl --system
sysctl net.ipv4.ip_forward net.ipv6.conf.all.forwarding
```

**Common traps:** installing the package does not enable its service: without `systemctl enable` it is gone after a reboot. `sysctl -w` is lost after a reboot: also write the settings to a file in `/etc/sysctl.d/` and load it with `sysctl --system`.

---

## Question 18: Busiest Pod (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n cpu-stress top pod -l app=cpu-stress --sort-by=cpu
kubectl -n cpu-stress top pod -l app=cpu-stress --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > /home/candidate/high-cpu-pod.txt
```

**Common trap:** `kubectl top pod -A --sort-by=cpu` needs a moment after metrics-server starts; write the Pod name, not the Deployment name.
