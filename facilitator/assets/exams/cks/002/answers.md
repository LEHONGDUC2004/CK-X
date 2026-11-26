# CKS 2026 Simulation A — Solutions

Kubernetes **v1.35**, kubeadm clusters (kind). One cluster per server:

| Server | Cluster | Nodes |
|---|---|---|
| `ssh ckad9999` | cluster1 | `cluster1-control-plane`, `cluster1-worker` |
| `ssh ckad9988` | cluster2 | `cluster2-control-plane`, `cluster2-worker` |
| `ssh ckad9977` | cluster3 | `cluster3-control-plane`, `cluster3-worker` |

`ssh <node>` from a server opens a root shell on that node (`ssh controlplane`, `ssh node01` also work). Before editing a static Pod manifest, **back it up outside** `/etc/kubernetes/manifests` (e.g. `cp kube-apiserver.yaml /root/`). After an edit, watch the API server come back with `watch crictl ps` and `crictl logs <id>` if it does not.

---

## Q1 — Default deny with DNS (cluster1)

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-policy
  namespace: prod
spec:
  podSelector: {}
  policyTypes: ["Ingress", "Egress"]
  egress:
  - ports:
    - {protocol: UDP, port: 53}
    - {protocol: TCP, port: 53}
```

---

## Q2 — Ingress with TLS (cluster1)

```bash
kubectl -n secure-web create secret tls web-cert \
  --cert=/home/candidate/web/web.k8s.local.crt --key=/home/candidate/web/web.k8s.local.key
```

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web
  namespace: secure-web
  annotations:
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
spec:
  ingressClassName: nginx
  tls:
  - hosts: [web.k8s.local]
    secretName: web-cert
  rules:
  - host: web.k8s.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service: {name: web, port: {number: 80}}
```

---

## Q3 — ServiceAccount token via projected volume (cluster1)

```bash
kubectl -n monitoring patch sa stats-monitor-sa -p '{"automountServiceAccountToken": false}'
kubectl -n monitoring edit deploy stats-monitor
```

```yaml
    spec:
      serviceAccountName: stats-monitor-sa
      containers:
      - name: monitor
        # ...
        volumeMounts:
        - name: token
          mountPath: /var/run/secrets/kubernetes.io/serviceaccount
          readOnly: true
      volumes:
      - name: token
        projected:
          sources:
          - serviceAccountToken:
              path: token
              expirationSeconds: 3600
```

---

## Q4 — Container hardening (cluster1)

```yaml
        securityContext:
          runAsUser: 20000
          readOnlyRootFilesystem: true
          allowPrivilegeEscalation: false
```

(`kubectl -n lamp edit deploy lamp-deployment`, container level.)

---

## Q5 — Pod Security Standard `restricted` (cluster1)

```bash
kubectl -n restricted-ns get events | grep FailedCreate   # shows every violation
```

Fix: replace the `hostPath` volume with `emptyDir`, add the restricted securityContext:

```yaml
    spec:
      securityContext:
        runAsNonRoot: true
        seccompProfile: {type: RuntimeDefault}
      containers:
      - name: web
        image: nginxinc/nginx-unprivileged:1.27-alpine
        securityContext:
          allowPrivilegeEscalation: false
          capabilities: {drop: ["ALL"]}
        volumeMounts:
        - {name: logs, mountPath: /var/log/nginx}
      volumes:
      - name: logs
        emptyDir: {}
```

---

## Q6 — RBAC least privilege (cluster1)

```bash
kubectl -n rbac-dev edit role dev-role
#   rules:
#   - apiGroups: [""]
#     resources: ["pods"]
#     verbs: ["get", "list", "watch"]
kubectl -n rbac-dev create role dev-role-2 --verb=update --resource=deployments.apps
kubectl -n rbac-dev create rolebinding dev-rb-2 --role=dev-role-2 --serviceaccount=rbac-dev:dev-sa
kubectl auth can-i delete pods -n rbac-dev --as=system:serviceaccount:rbac-dev:dev-sa   # no
```

---

## Q7 — Secrets (cluster1)

```bash
kubectl -n security get secret db-credentials -o jsonpath='{.data.username}' | base64 -d > /home/candidate/user.txt
kubectl -n security get secret db-credentials -o jsonpath='{.data.password}' | base64 -d > /home/candidate/pass.txt
kubectl -n security create secret generic app-secret --from-literal=username=appuser --from-literal='password=Sup3rS3cret!'
```

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: secret-pod
  namespace: security
spec:
  containers:
  - name: redis
    image: redis:8.2-alpine
    volumeMounts:
    - {name: app-secret, mountPath: /etc/app-secret, readOnly: true}
  volumes:
  - name: app-secret
    secret: {secretName: app-secret}
```

---

## Q8 — gVisor RuntimeClass (cluster1)

```yaml
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata:
  name: untrusted
handler: runsc
```

```bash
for d in $(kubectl -n server get deploy -o name); do
  kubectl -n server patch $d -p '{"spec":{"template":{"spec":{"runtimeClassName":"untrusted"}}}}'
done
kubectl -n server exec deploy/api -- dmesg
```

---

## Q9 — SBOM with bom (cluster1)

```bash
kubectl -n alpine get deploy alpine -o jsonpath='{range .spec.template.spec.containers[*]}{.name} {.image}{"\n"}{end}'
for i in alpine:3.19 alpine:3.20 alpine:3.22; do echo "$i: $(trivy image -q --list-all-pkgs -f json $i | jq -r '.Results[0].Packages[] | select(.Name=="libcrypto3") | .Version')"; done
# alpine:3.20 -> 3.3.x
bom generate --image alpine:3.20 --format tag-value --output /home/candidate/alpine.spdx
kubectl -n alpine edit deploy alpine        # remove container alpine-b
```

(`bom document outline /home/candidate/alpine.spdx` shows the packages too.)

---

## Q10 — Trivy (cluster1)

```bash
kubectl -n scan get pods -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[*].image
for i in nginx:1.19 httpd:2.4.39 busybox:1.37 registry.k8s.io/pause:3.10; do
  echo "$i $(trivy image -q --severity HIGH,CRITICAL -f json $i | jq '[.Results[]?.Vulnerabilities[]?] | length')"
done
kubectl -n scan delete pod web-legacy httpd-old
```

---

## Q11 — Static analysis (cluster1)

- `Dockerfile`: `USER root` → `USER nobody`
- `deployment.yaml`: `privileged: true` → `privileged: false`

---

## Q12 — Audit logging (cluster2)

`/etc/kubernetes/logpolicy/audit-policy.yaml` (order matters: first matching rule wins):

```yaml
apiVersion: audit.k8s.io/v1
kind: Policy
omitStages:
- "RequestReceived"
rules:
- level: None
  resources:
  - group: "coordination.k8s.io"
    resources: ["leases"]
- level: RequestResponse
  resources:
  - group: ""
    resources: ["namespaces"]
- level: Metadata
  resources:
  - group: ""
    resources: ["secrets", "configmaps"]
- level: Metadata
```

`/etc/kubernetes/manifests/kube-apiserver.yaml`:

```yaml
    - --audit-policy-file=/etc/kubernetes/logpolicy/audit-policy.yaml
    - --audit-log-path=/var/log/kubernetes/audit-logs.txt
    - --audit-log-maxbackup=2
    - --audit-log-maxage=10
...
    volumeMounts:
    - {mountPath: /etc/kubernetes/logpolicy, name: audit-policy, readOnly: true}
    - {mountPath: /var/log/kubernetes, name: audit-logs}
...
  volumes:
  - {name: audit-policy, hostPath: {path: /etc/kubernetes/logpolicy, type: DirectoryOrCreate}}
  - {name: audit-logs, hostPath: {path: /var/log/kubernetes, type: DirectoryOrCreate}}
```

```bash
tail -f /var/log/kubernetes/audit-logs.txt | jq -c '{level, verb, resource: .objectRef.resource}'
```

---

## Q13 — API server hardening (cluster2)

```yaml
    - --anonymous-auth=false
    - --authorization-mode=Node,RBAC
    - --enable-admission-plugins=NodeRestriction
```

```bash
kubectl get clusterrolebinding -o json | jq -r '.items[] | select(.subjects[]?.name=="system:anonymous") | .metadata.name'
kubectl delete clusterrolebinding system-anonymous-access
curl -k https://localhost:6443/api     # 401 Unauthorized
```

---

## Q14 — Encryption at rest (cluster2)

```yaml
# /etc/kubernetes/enc/encryption.yaml
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
- resources: ["secrets"]
  providers:
  - aescbc:
      keys:
      - name: key1
        secret: MTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTI=
  - identity: {}
```

```yaml
    - --encryption-provider-config=/etc/kubernetes/enc/encryption.yaml
...
    - {mountPath: /etc/kubernetes/enc, name: enc, readOnly: true}
...
  - {name: enc, hostPath: {path: /etc/kubernetes/enc, type: DirectoryOrCreate}}
```

```bash
kubectl -n confidential get secrets -o json | kubectl replace -f -      # re-write = encrypt
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key \
  get /registry/secrets/confidential/db-password | hexdump -C | head      # k8s:enc:aescbc:v1:key1
```

---

## Q15 — kube-bench findings (cluster2)

```bash
ssh cluster2-worker
vim /var/lib/kubelet/config.yaml
#   authentication.anonymous.enabled: false
#   authorization.mode: Webhook
#   readOnlyPort: 0
systemctl restart kubelet
exit
ssh cluster2-control-plane
vim /etc/kubernetes/manifests/etcd.yaml      # - --client-cert-auth=true
```

---

## Q16 — Falco (cluster2)

```bash
ssh cluster2-worker
journalctl -u falco-modern-bpf --no-pager | grep -i shadow | tail -3
#   ... file=/etc/shadow ... k8s_pod_name=cache-warmer-xxxx k8s_ns_name=apps
exit
kubectl -n apps scale deploy cache-warmer --replicas=0
```

---

## Q17 — ImagePolicyWebhook (cluster3)

```bash
ssh cluster3-control-plane
cp /etc/kubernetes/manifests/kube-apiserver.yaml /root/
vim /etc/kubernetes/epconfig/admission_configuration.yaml   # defaultAllow: false
vim /etc/kubernetes/epconfig/kubeconfig.yaml                # server: https://image-bouncer-webhook.local:1323/image_policy
vim /etc/kubernetes/manifests/kube-apiserver.yaml
```

```yaml
    - --enable-admission-plugins=NodeRestriction,ImagePolicyWebhook
    - --admission-control-config-file=/etc/kubernetes/epconfig/admission_configuration.yaml
...
    - {mountPath: /etc/kubernetes/epconfig, name: epconfig, readOnly: true}
...
  - {name: epconfig, hostPath: {path: /etc/kubernetes/epconfig, type: DirectoryOrCreate}}
```

```bash
exit
kubectl apply -f /home/candidate/vulnerable-manifest.yaml   # Forbidden: image policy webhook backend denied ...
```

---

## Q18 — Upgrade a worker node (cluster3)

```bash
kubectl drain cluster3-worker --ignore-daemonsets --delete-emptydir-data
ssh cluster3-worker
apt-mark unhold kubeadm kubelet
apt-get update && apt-get install -y kubeadm=1.35.8-1.1
kubeadm upgrade node
apt-get install -y kubelet=1.35.8-1.1
apt-mark hold kubeadm kubelet
systemctl daemon-reload && systemctl restart kubelet
exit
kubectl uncordon cluster3-worker
kubectl get nodes
```
