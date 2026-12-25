# CKS-001 Real-Exam Simulation 1 — Answers

17 tasks, 100%, weighted like the CKS curriculum: Cluster Setup 15, Cluster Hardening 15, System Hardening 10, Minimize Microservice Vulnerabilities 20, Supply Chain Security 20, Monitoring, Logging and Runtime Security 20. Pass mark of the real exam: 67%.

Kubernetes v1.37, clusters built with kubeadm (kind). Every task names its server: run `ssh <server>` first, each server has its own cluster. From a server, `ssh <node-name>` opens a root shell on a node. Before you edit a static Pod manifest, copy it to a place outside `/etc/kubernetes/manifests` (for example `/root/`).

---

## Question 1: Restrict ingress by namespace and Pod (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n team-a delete networkpolicy allow-all
```

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: api-ingress, namespace: team-a}
spec:
  podSelector: {matchLabels: {role: api}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector: {matchLabels: {team: frontend}}
      podSelector: {matchLabels: {role: frontend}}
    ports: [{protocol: TCP, port: 8080}]
```

**Common trap:** NetworkPolicies are additive: as long as `allow-all` exists, a stricter policy changes nothing. `namespaceSelector` and `podSelector` belong in the same list item (AND); with a second dash they mean OR.

---

## Question 2: Serve an Ingress over HTTPS (5%)

> Server: `ssh ckad9999`

```bash
kubectl -n shop create secret tls shop-tls --cert=/opt/course/2/shop.crt --key=/opt/course/2/shop.key
kubectl -n shop edit ingress shop
```

```yaml
spec:
  ingressClassName: nginx
  tls:
  - hosts: [shop.secure.local]
    secretName: shop-tls
```

With a `tls` section, ingress-nginx redirects HTTP to HTTPS (308) for this host. Test through the controller Service in namespace `ingress-nginx` with `curl --resolve`.

**Common trap:** a Secret of type `Opaque` or with other key names. The controller then serves its own fake certificate.

---

## Question 3: Find and remove Pods that violate baseline (7%)

> Server: `ssh ckad9999`

```bash
kubectl label --dry-run=server --overwrite ns legacy-apps pod-security.kubernetes.io/enforce=baseline    # the warnings name the Pods
printf 'debug\nnetmon\nlogsync\n' > /opt/course/3/violating.txt
kubectl label ns legacy-apps pod-security.kubernetes.io/enforce=baseline pod-security.kubernetes.io/warn=restricted
kubectl -n legacy-apps delete pod debug netmon logsync
```

**Common trap:** the label does not remove running Pods. A Pod that runs as root (`cache`) violates `restricted`, but not `baseline`.

---

## Question 4: Move a Secret from environment to a volume (7%)

> Server: `ssh ckad9999`

```bash
kubectl -n billing patch secret billing-db -p '{"stringData":{"password":"N3w-Pass-2026"}}'
kubectl -n billing edit deploy billing
```

```yaml
      containers:
      - name: billing
        # env DB_PASSWORD removed
        volumeMounts:
        - {name: db, mountPath: /etc/billing, readOnly: true}
      volumes:
      - name: db
        secret: {secretName: billing-db, defaultMode: 0400}
```

**Common trap:** in JSON (`kubectl patch`) the mode is decimal: `0400` is `256`. In YAML `0400` works.

---

## Question 5: Use a given seccomp profile (5%)

> Server: `ssh ckad9999`

```bash
ssh cluster1-worker
mkdir -p /var/lib/kubelet/seccomp/profiles
cp /opt/course/5/deny-chmod.json /var/lib/kubelet/seccomp/profiles/
exit
```

```yaml
apiVersion: v1
kind: Pod
metadata: {name: chmod-guard, namespace: seccomp}
spec:
  nodeName: cluster1-worker
  securityContext:
    seccompProfile: {type: Localhost, localhostProfile: profiles/deny-chmod.json}
  containers:
  - {name: main, image: busybox:1.37, command: ["sleep", "3600"]}
```

**Common trap:** `localhostProfile` is relative to `/var/lib/kubelet/seccomp`, and the profile must be on the node where the Pod runs.

---

## Question 6: Scan an SBOM (7%)

> Server: `ssh ckad9999`

```bash
trivy image --skip-db-update --format cyclonedx --output /opt/course/6/sbom.cdx.json nginx:1.19
trivy sbom --skip-db-update --severity CRITICAL -f json /opt/course/6/sbom.cdx.json \
  | jq -r '.Results[]?.Vulnerabilities[]?.VulnerabilityID' | sort -u > /opt/course/6/critical.txt
```

**Common trap:** the same CVE is reported once per affected package. `sort -u` keeps every ID once.

---

## Question 7: Fix critical kubesec findings (6%)

> Server: `ssh ckad9999`

```bash
kubesec scan /opt/course/7/deploy.yaml | jq '.[0].scoring.critical'
vim /opt/course/7/deploy.yaml      # remove hostPID, privileged, allowPrivilegeEscalation: true and the capability SYS_ADMIN
kubectl apply -f /opt/course/7/deploy.yaml
kubectl -n kubesec rollout status deploy/webapp
```

**Common trap:** fixing only the file. The Deployment in the cluster stays privileged until the file is applied. `nginx:1.27-alpine` still has to start: do not make its root file system read-only without writable volumes.

---

## Question 8: Remove cluster-admin from a ServiceAccount (5%)

> Server: `ssh ckad9988`

```bash
kubectl delete clusterrolebinding ci-bot-admin
kubectl -n cicd create role deploy-patcher --verb=get,list,watch,patch --resource=deployments.apps
kubectl -n cicd create rolebinding deploy-patcher --role=deploy-patcher --serviceaccount=cicd:ci-bot
kubectl auth can-i --list -n cicd --as=system:serviceaccount:cicd:ci-bot
```

**Common trap:** leaving the ClusterRoleBinding in place. Permissions only add up, so a new Role restricts nothing.

---

## Question 9: Remove unneeded API tokens (5%)

> Server: `ssh ckad9988`

```bash
for sa in reporter default; do kubectl -n reports patch sa $sa -p '{"automountServiceAccountToken": false}'; done
kubectl -n reports delete secret reporter-token
kubectl -n reports rollout restart deploy report-gen report-ui
kubectl -n reports get pods -o yaml | grep -c serviceAccountToken      # 0
```

**Common trap:** the setting is applied when a Pod is created. Pods that already run keep their token until the restart.

---

## Question 10: Write a Falco rule (7%)

> Server: `ssh ckad9988`

```yaml
# cluster2-worker: /etc/falco/falco_rules.local.yaml
- rule: Package manager in container
  desc: a package manager was started inside a container
  condition: spawned_process and container and proc.name in (apk, apt, apt-get, dpkg, yum, dnf, rpm)
  output: "PKGMGR time=%evt.time ns=%k8s.ns.name pod=%k8s.pod.name proc=%proc.name cmd=%proc.cmdline"
  priority: WARNING
```

```bash
falco -V /etc/falco/falco_rules.yaml -V /etc/falco/falco_rules.local.yaml
systemctl restart falco-modern-bpf
journalctl -u falco-modern-bpf -f -o cat | grep PKGMGR                 # pod=inventory-sync-...
journalctl -u falco-modern-bpf --no-pager -o cat | grep PKGMGR | grep 'ns=apps' > /opt/course/10/falco.log
exit
kubectl -n apps scale deploy inventory-sync --replicas=0
```

**Common trap:** scaling the Deployment down before the alerts are saved, and saving alerts of other namespaces or lines without Pod fields.

---

## Question 11: Investigate an audit log (7%)

> Server: `ssh ckad9988`

```bash
ssh cluster2-control-plane
jq -r 'select(.objectRef.resource=="secrets" and .objectRef.name=="prod-db" and .objectRef.namespace=="finance")
       | [.user.username, .verb, .responseStatus.code] | @tsv' /var/log/kubernetes/audit/audit.log
exit
echo system:serviceaccount:ops:metrics-sync > /opt/course/11/culprit.txt
kubectl -n finance get rolebinding -o wide
kubectl -n finance delete rolebinding metrics-sync-read
```

**Common trap:** not every line is a successful read. `intern` got a `403`, `ledger-sync` read the Secret `prod-db` of another namespace.

---

## Question 12: Run a Pod in gVisor (6%)

> Server: `ssh ckad9988`

```yaml
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata: {name: gvisor}
handler: runsc
---
apiVersion: v1
kind: Pod
metadata: {name: sandboxed, namespace: sandbox}
spec:
  runtimeClassName: gvisor
  nodeSelector: {kubernetes.io/hostname: cluster2-worker}
  containers:
  - {name: main, image: busybox:1.37, command: ["sleep", "3600"]}
```

```bash
kubectl -n sandbox exec sandboxed -- uname -r > /opt/course/12/kernel.txt
```

**Common trap:** only `cluster2-worker` has the runtime. On another node the Pod stays in `ContainerCreating` (`no runtime for "runsc" is configured`).

---

## Question 13: Fix kube-bench findings of the control plane (5%)

> Server: `ssh ckad9977`

```bash
ssh cluster3-control-plane
kube-bench run --targets master,etcd --config-dir /etc/kube-bench/cfg | grep FAIL
cd /etc/kubernetes/manifests
vim kube-apiserver.yaml kube-controller-manager.yaml kube-scheduler.yaml   # - --profiling=false
vim etcd.yaml                                                              # - --client-cert-auth=true
```

**Common trap:** editors that write backup files (`*.bak`, `*~`) into `/etc/kubernetes/manifests`: the kubelet starts every file in this directory. Wait until all four Pods are Ready again.

---

## Question 14: Remove an unwanted service from a node (5%)

> Server: `ssh ckad9977`

```bash
ssh cluster3-worker
ss -ltnp 'sport = :2323'                    # systemd itself listens: a socket unit
systemctl list-sockets --all | grep 2323    # legacy-echo.socket
systemctl disable --now legacy-echo.socket
rm /etc/systemd/system/legacy-echo.socket /etc/systemd/system/legacy-echo@.service
systemctl daemon-reload
ss -ltn | grep 2323
```

**Common trap:** looking for a process to kill. With socket activation `systemd` holds the port and starts the service only when somebody connects.

---

## Question 15: Allow only trusted registries (7%)

> Server: `ssh ckad9977`

```yaml
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata: {name: registry-allowlist}
spec:
  failurePolicy: Fail
  matchConstraints:
    resourceRules:
    - {apiGroups: [""], apiVersions: ["v1"], operations: ["CREATE", "UPDATE"], resources: ["pods"]}
  validations:
  - expression: >-
      (object.spec.containers + object.spec.?initContainers.orValue([])).all(c,
        c.image.startsWith('registry.k8s.io/') || c.image.startsWith('docker.io/library/'))
    message: image registry is not allowed
---
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata: {name: registry-allowlist-binding}
spec:
  policyName: registry-allowlist
  validationActions: [Deny]
  matchResources:
    namespaceSelector: {matchLabels: {registry-policy: enforced}}
```

**Common trap:** `startsWith('registry.k8s.io')` without the slash also matches `registry.k8s.io.evil.com/...`. `initContainers` is optional: without `?` and `orValue` the expression fails for Pods that have none.

---

## Question 16: Create a user with a client certificate (5%)

> Server: `ssh ckad9977`

```bash
cd /opt/course/16
openssl genrsa -out auditor.key 2048
openssl req -new -key auditor.key -subj "/CN=auditor" -out auditor.csr
kubectl apply -f - <<YAML
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata: {name: auditor}
spec:
  request: $(base64 -w0 < auditor.csr)
  signerName: kubernetes.io/kube-apiserver-client
  usages: ["client auth"]
YAML
kubectl certificate approve auditor
kubectl get csr auditor -o jsonpath='{.status.certificate}' | base64 -d > auditor.crt
kubectl -n audit create role pod-lister --verb=list --resource=pods
kubectl -n audit create rolebinding pod-lister --role=pod-lister --user=auditor

cp $KUBECONFIG auditor.kubeconfig                                             # same cluster entry, then replace the user
export K="kubectl --kubeconfig auditor.kubeconfig config"
$K set-credentials auditor --client-certificate=auditor.crt --client-key=auditor.key --embed-certs=true
$K set-context auditor --cluster=kind-cluster3 --user=auditor && $K use-context auditor
$K delete-user kind-cluster3; $K delete-context kind-cluster3                 # the admin credentials must not stay in the file
kubectl --kubeconfig auditor.kubeconfig auth whoami
```

**Common trap:** `--embed-certs=true` is needed, otherwise the kubeconfig only contains paths. Do not hand out a copy that still holds the admin user.

---

## Question 17: Delete Pods that are not immutable (6%)

> Server: `ssh ckad9977`

```bash
kubectl -n immutable get pods -o json | jq -r '.items[] | .metadata.name as $p | .spec.containers[]
  | [$p, .name, "privileged=\(.securityContext.privileged // false)", "readOnly=\(.securityContext.readOnlyRootFilesystem // false)"] | @tsv'
kubectl -n immutable delete pod agent worker sidecar-app
```

**Common trap:** a Pod with several containers is only immutable if all of them are (`sidecar-app`). A privileged container is not immutable, even with a read-only root file system (`agent`).
