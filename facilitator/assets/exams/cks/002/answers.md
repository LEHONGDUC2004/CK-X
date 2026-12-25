# CKS-002 Real-Exam Simulation 2 — Answers

20 tasks, 100%, weighted like the CKS curriculum: Cluster Setup 15, Cluster Hardening 15, System Hardening 10, Minimize Microservice Vulnerabilities 20, Supply Chain Security 20, Monitoring, Logging and Runtime Security 20. Pass mark of the real exam: 67%.

Kubernetes v1.37, clusters built with kubeadm (kind). Every task names its server: run `ssh <server>` first, each server has its own cluster. From a server, `ssh <node-name>` opens a root shell on a node. Before you edit a static Pod manifest, copy it to a place outside `/etc/kubernetes/manifests` (for example `/root/`). After the edit, follow the restart with `watch crictl ps`; if the container does not come back, read `crictl logs <id>` or `/var/log/pods/`.

---

## Question 1: Default deny with DNS (5%)

> Server: `ssh ckad9999`

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: deny-policy, namespace: prod}
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
  egress:
  - ports:
    - {protocol: UDP, port: 53}
    - {protocol: TCP, port: 53}
```

**Common trap:** leaving out `Ingress` in `policyTypes`. With only an `egress` section and no `policyTypes`, ingress stays open. DNS needs TCP as well as UDP.

---

## Question 2: Ingress with TLS and redirect (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n secure-web create secret tls web-cert --cert=/opt/course/2/web.k8s.local.crt --key=/opt/course/2/web.k8s.local.key
```

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web
  namespace: secure-web
  annotations: {nginx.ingress.kubernetes.io/ssl-redirect: "true"}
spec:
  ingressClassName: nginx
  tls: [{hosts: [web.k8s.local], secretName: web-cert}]
  rules:
  - host: web.k8s.local
    http:
      paths:
      - {path: /, pathType: Prefix, backend: {service: {name: web, port: {number: 80}}}}
```

Test through the controller: `kubectl -n ingress-nginx get svc ingress-nginx-controller`, then `curl -kv --resolve web.k8s.local:443:<ip> https://web.k8s.local` from a Pod or a node.

**Common trap:** trusting the default. ingress-nginx normally redirects a host with TLS by itself, but this controller has it switched off (`ssl-redirect: "false"` in its ConfigMap). Test the plain HTTP request. `force-ssl-redirect` works too.

---

## Question 3: ServiceAccount token through a projected volume (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n monitoring patch sa stats-monitor-sa -p '{"automountServiceAccountToken": false}'
kubectl -n monitoring edit deploy stats-monitor
```

```yaml
      containers:
      - name: monitor
        volumeMounts:
        - {name: token, mountPath: /var/run/secrets/kubernetes.io/serviceaccount, readOnly: true}
      volumes:
      - name: token
        projected:
          sources:
          - serviceAccountToken: {path: token, expirationSeconds: 3600}
```

**Common trap:** changing only the ServiceAccount. Running Pods keep their automounted token until they are recreated.

---

## Question 4: Container hardening (5%)

> Server: `ssh ckad9999`

```yaml
# kubectl -n lamp edit deploy lamp-deployment, container lamp
        securityContext:
          runAsUser: 20000
          readOnlyRootFilesystem: true
          allowPrivilegeEscalation: false
```

**Common trap:** `readOnlyRootFilesystem` and `allowPrivilegeEscalation` exist only on containers. In the Pod-level `securityContext` they are rejected or ignored.

---

## Question 5: Pod Security Standard restricted (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n restricted-ns get events | grep FailedCreate      # lists every violation
kubectl -n restricted-ns edit deploy pss-app
```

```yaml
    spec:
      securityContext:
        runAsNonRoot: true
        seccompProfile: {type: RuntimeDefault}
      containers:
      - name: web
        securityContext:
          allowPrivilegeEscalation: false
          capabilities: {drop: ["ALL"]}
      volumes:
      - {name: logs, emptyDir: {}}
```

**Common trap:** the `hostPath` volume. `baseline` and `restricted` both forbid it; `emptyDir` keeps the log directory writable.

---

## Question 6: Reduce RBAC permissions (4%)

> Server: `ssh ckad9999`

```bash
kubectl -n rbac-dev edit role dev-role        # rules: apiGroups [""], resources ["pods"], verbs ["get","list","watch"]
kubectl -n rbac-dev create role dev-role-2 --verb=update --resource=deployments.apps
kubectl -n rbac-dev create rolebinding dev-rb-2 --role=dev-role-2 --serviceaccount=rbac-dev:dev-sa
kubectl auth can-i --list -n rbac-dev --as=system:serviceaccount:rbac-dev:dev-sa
```

**Common trap:** leaving `apiGroups: ["*"]` or `resources: ["*"]` behind when only the verbs are changed.

---

## Question 7: Write a seccomp profile (5%)

> Server: `ssh ckad9999`

```bash
ssh cluster1-worker
cat > /var/lib/kubelet/seccomp/profiles/no-unshare.json <<'JSON'
{
  "defaultAction": "SCMP_ACT_ALLOW",
  "syscalls": [{"names": ["unshare", "mount"], "action": "SCMP_ACT_ERRNO"}]
}
JSON
exit
kubectl -n sandbox edit deploy shell-box
```

```yaml
      containers:
      - name: shell
        securityContext:
          capabilities: {add: ["SYS_ADMIN"]}
          seccompProfile: {type: Localhost, localhostProfile: profiles/no-unshare.json}
```

**Common trap:** `localhostProfile` is relative to `/var/lib/kubelet/seccomp`. An absolute path keeps the container in `CreateContainerError`.

---

## Question 8: Sandbox Pods with gVisor (5%)

> Server: `ssh ckad9999`

```bash
kubectl apply -f - <<'YAML'
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata: {name: untrusted}
handler: runsc
YAML
for d in $(kubectl -n server get deploy -o name); do
  kubectl -n server patch $d -p '{"spec":{"template":{"spec":{"runtimeClassName":"untrusted"}}}}'
done
kubectl -n server exec deploy/api -- dmesg
```

**Common trap:** missing one of the three Deployments. List them all before patching.

---

## Question 9: SBOM of the right image (5%)

> Server: `ssh ckad9999`

```bash
for i in alpine:3.19 alpine:3.20 alpine:3.22; do
  echo "$i $(trivy image -q --list-all-pkgs -f json $i | jq -r '.Results[0].Packages[] | select(.Name=="libcrypto3") | .Version')"
done                                                            # alpine:3.20 has 3.3.x
bom generate --image alpine:3.20 --format tag-value --output /opt/course/9/alpine.spdx
kubectl -n alpine edit deploy alpine                            # remove container alpine-b
```

`kubectl -n alpine exec deploy/alpine -c alpine-b -- apk list --installed | grep libcrypto3` shows the version as well.

**Common trap:** removing the container first and scanning afterwards: note which image belongs to which container before you change the Deployment.

---

## Question 10: Find vulnerable images with Trivy (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n scan get pods -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[*].image
for i in $(kubectl -n scan get pods -o jsonpath='{.items[*].spec.containers[*].image}'); do
  echo "== $i"; trivy image -q --severity HIGH,CRITICAL $i | grep -E '^Total'
done
kubectl -n scan delete pod web-legacy httpd-old
```

**Common trap:** an image can have several `Total` lines (operating system and application packages). One finding in any of them counts.

---

## Question 11: Static analysis of a Dockerfile and a manifest (5%)

> Server: `ssh ckad9999`

- `Dockerfile`: `USER root` becomes `USER nobody`
- `deployment.yaml`: `privileged: true` becomes `privileged: false`

**Common trap:** adding a second `USER` line or removing the field. The task only allows changes of existing lines.

---

## Question 12: Audit logging (7%)

> Server: `ssh ckad9988`

```yaml
# cluster2-control-plane: /etc/kubernetes/logpolicy/audit-policy.yaml
apiVersion: audit.k8s.io/v1
kind: Policy
omitStages: ["RequestReceived"]
rules:
- level: None
  resources: [{group: "coordination.k8s.io", resources: ["leases"]}]
- level: RequestResponse
  resources: [{group: "", resources: ["namespaces"]}]
- level: Metadata
  resources: [{group: "", resources: ["secrets", "configmaps"]}]
- level: Metadata
```

```yaml
# /etc/kubernetes/manifests/kube-apiserver.yaml
    - --audit-policy-file=/etc/kubernetes/logpolicy/audit-policy.yaml
    - --audit-log-path=/var/log/kubernetes/audit-logs.txt
    - --audit-log-maxbackup=2
    - --audit-log-maxage=10
    volumeMounts:
    - {name: audit-policy, mountPath: /etc/kubernetes/logpolicy, readOnly: true}
    - {name: audit-log, mountPath: /var/log/kubernetes}
  volumes:
  - {name: audit-policy, hostPath: {path: /etc/kubernetes/logpolicy, type: DirectoryOrCreate}}
  - {name: audit-log, hostPath: {path: /var/log/kubernetes, type: DirectoryOrCreate}}
```

**Common trap:** the first matching rule wins, so the catch-all `level: Metadata` must be the last rule. The log directory must be mounted writable.

---

## Question 13: Harden the API server (4%)

> Server: `ssh ckad9988`

```yaml
# cluster2-control-plane: /etc/kubernetes/manifests/kube-apiserver.yaml
    - --anonymous-auth=false
    - --authorization-mode=Node,RBAC
    - --enable-admission-plugins=NodeRestriction
```

```bash
kubectl get clusterrolebinding -o json | jq -r '.items[] | select(.subjects[]?.name=="system:anonymous") | .metadata.name'
kubectl delete clusterrolebinding system-anonymous-access
curl -k https://localhost:6443/api                            # 401
```

**Common trap:** stopping after the flags. The ClusterRoleBinding would give everything back to anonymous users as soon as somebody enables anonymous access again.

---

## Question 14: Encrypt Secrets at rest (5%)

> Server: `ssh ckad9988`

```yaml
# cluster2-control-plane: /etc/kubernetes/enc/encryption.yaml
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
- resources: ["secrets"]
  providers:
  - aescbc:
      keys:
      - {name: key1, secret: MTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTI=}
  - identity: {}
```

```yaml
# /etc/kubernetes/manifests/kube-apiserver.yaml
    - --encryption-provider-config=/etc/kubernetes/enc/encryption.yaml
    volumeMounts:
    - {name: enc, mountPath: /etc/kubernetes/enc, readOnly: true}
  volumes:
  - {name: enc, hostPath: {path: /etc/kubernetes/enc, type: DirectoryOrCreate}}
```

```bash
kubectl -n confidential get secrets -o json | kubectl replace -f -          # writing a Secret again encrypts it
etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key \
  get /registry/secrets/confidential/db-password | head -c 100               # k8s:enc:aescbc:v1:key1:
```

**Common trap:** existing Secrets stay unencrypted until they are written again. `identity` must be the last provider; as the first one it would keep writing plain text.

---

## Question 15: Fix kube-bench findings (5%)

> Server: `ssh ckad9988`

```bash
ssh cluster2-worker
vim /var/lib/kubelet/config.yaml      # authentication.anonymous.enabled: false, authorization.mode: Webhook, readOnlyPort: 0
systemctl restart kubelet
exit
ssh cluster2-control-plane
vim /etc/kubernetes/manifests/etcd.yaml                       # - --client-cert-auth=true
```

**Common trap:** forgetting `systemctl restart kubelet`: the kubelet reads its configuration file only when it starts.

---

## Question 16: Find a Pod with Falco (7%)

> Server: `ssh ckad9988`

```bash
ssh cluster2-worker
journalctl -u falco-modern-bpf --no-pager | grep -i shadow | tail -3       # ... k8s_pod_name=cache-warmer-... k8s_ns_name=apps
exit
kubectl -n apps scale deploy cache-warmer --replicas=0
```

**Common trap:** Falco also reports processes without Pod fields (`<NA>`). Use only alerts that name a Pod of namespace `apps`.

---

## Question 17: Restrict users of a node (5%)

> Server: `ssh ckad9988`

```bash
ssh cluster2-worker
cat /etc/sudoers.d/deploy
visudo -f /etc/sudoers.d/deploy        # deploy ALL=(root) NOPASSWD: /usr/bin/systemctl restart kubelet
visudo -c
usermod -L -s /usr/sbin/nologin olduser
passwd -S olduser                      # L = locked
su - deploy -c 'sudo -l'
```

**Common trap:** `NOPASSWD: /usr/bin/systemctl` without the arguments allows every `systemctl` command. A locked password alone does not close the account: it can still log in with an SSH key, so the shell matters too.

---

## Question 18: ImagePolicyWebhook (5%)

> Server: `ssh ckad9977`

```bash
ssh cluster3-control-plane
cp /etc/kubernetes/manifests/kube-apiserver.yaml /root/
vim /etc/kubernetes/epconfig/admission_configuration.yaml     # defaultAllow: false
vim /etc/kubernetes/epconfig/kubeconfig.yaml                  # server: https://image-bouncer-webhook.local:1323/image_policy
vim /etc/kubernetes/manifests/kube-apiserver.yaml
```

```yaml
    - --enable-admission-plugins=NodeRestriction,ImagePolicyWebhook
    - --admission-control-config-file=/etc/kubernetes/epconfig/admission_configuration.yaml
    volumeMounts:
    - {name: epconfig, mountPath: /etc/kubernetes/epconfig, readOnly: true}
  volumes:
  - {name: epconfig, hostPath: {path: /etc/kubernetes/epconfig, type: DirectoryOrCreate}}
```

```bash
exit
kubectl apply -f /opt/course/18/vulnerable-manifest.yaml      # Forbidden: image policy webhook backend denied ...
```

**Common trap:** without the `hostPath` mount the API server cannot read the configuration and does not start.

---

## Question 19: Who listens on this port? (6%)

> Server: `ssh ckad9977`

```bash
ssh cluster3-worker
ss -ltnp 'sport = :6666'                                      # users:(("nc",pid=12345,fd=3))
cat /proc/12345/cgroup                                        # .../cri-containerd-<container id>.scope
crictl inspect <container id> | jq '.status.labels'           # Pod name and namespace
exit
echo batch-jobs/report-gen-xxxxxxxxxx-xxxxx > /opt/course/19/listener.txt
kubectl -n batch-jobs scale deploy report-gen --replicas=0
```

**Common trap:** another Deployment listens on port `6667`. Write the name of the Pod, not of the Deployment, and write it down before you scale the Deployment to 0.

---

## Question 20: Upgrade a worker node (3%)

> Server: `ssh ckad9977`

```bash
kubectl drain cluster3-worker --ignore-daemonsets --delete-emptydir-data
ssh cluster3-worker
sed -i 's|/v1.36/|/v1.37/|' /etc/apt/sources.list.d/kubernetes.list
apt-mark unhold kubeadm kubelet
apt-get update && apt-get install -y kubeadm=1.37.0-1.1
kubeadm upgrade node
apt-get install -y kubelet=1.37.0-1.1
apt-mark hold kubeadm kubelet
systemctl daemon-reload && systemctl restart kubelet
exit
kubectl uncordon cluster3-worker
kubectl get nodes
```

**Common trap:** the apt repository of Kubernetes holds only one minor version. Change the URL to v1.37 first. Do not forget `kubectl uncordon`.
