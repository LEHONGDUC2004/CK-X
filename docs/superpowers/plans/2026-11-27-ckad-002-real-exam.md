# ckad-002 Real-Exam Rewrite — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the 20 old ckad-002 questions with 19 real-exam-style questions (100%, CKAD curriculum weights) whose untouched score is ≤2/100 and whose reference answers score 100/100.

**Architecture:** Same lab format as every CK-X lab: `assessment.json` + `scripts/setup/q<N>_setup.sh` + `scripts/validation/q<N>_s<k>_<slug>.sh` + `answers.md` + `config.json`, three servers. Checks share one sourced helper file. Development runs against live dev clusters by syncing `scripts/` straight into the jumphosts (no rebuild per iteration); one facilitator rebuild at the end for the full end-to-end run.

**Tech Stack:** bash, kubectl 1.37, helm 3.22, docker 29 (per-jumphost dockerd), jq, python3 (jumphost only), k3s 1.31.5 clusters.

**Spec:** `docs/superpowers/specs/2026-11-27-ckad-002-real-exam-design.md` (and the checklist `docs/superpowers/specs/2026-11-27-real-exam-checklist-design.md`). Read both.

## Global Constraints

- Lab dir: `facilitator/assets/exams/ckad/002/`. Repo root: `/Users/sen/Greatest-plan/k8s/CK-X`. Branch: `feat/real-exam-labs`.
- Servers: `ckad9999`→cluster1 (compose service `jumphost`), `ckad9988`→cluster2 (`jumphost-2`), `ckad9977`→cluster3 (`jumphost-3`). Setup and checks run as `candidate` (uid 0) with `KUBECONFIG=/home/candidate/.kube/kubeconfig-<cluster>` already exported.
- Every question text starts with `Task weight: N%` then a blank line then ``Use: `ssh <host>` ``. English. Every name (resource, container, file, port, label, namespace) written out.
- Sum of a question's check weights = its %. `config.json` `totalMarks: 100`.
- Checks read normalized state (`kubectl get -o jsonpath/json`, endpoints, `auth can-i`, exec, in-cluster curl). Never grep YAML text. Accept every valid form the text allows.
- No check passes on the untouched lab, except ones that only say "pre-built resource still exists" (total ≤2). Design below has **zero** such checks; keep it that way.
- Setup is idempotent: delete-and-recreate its namespace/files/containers, then create state. Namespaces are created by setup; question text never asks to create them.
- Images only: `nginx:1.25-alpine`, `nginx:1.26-alpine`, `busybox:1.36`, `postgres:16-alpine`, `curlimages/curl:8.11.0`. Nothing else from the internet during the exam.
- Files the candidate reads/writes live in `/opt/course/<N>/` on the question's server.
- labs.json entry: `"name": "02 · CKAD Real-Exam Simulation · [Hard] · ✦ Claude gen"`, `examDurationInMinutes: 120`.
- **Terminate exam `6fa77271` only after Sen says yes, and before any facilitator rebuild.** Back up `exam-reports/` first.

## Review Focus

1. **Alternative valid forms** (native sidecar vs regular container, `envFrom` vs `valueFrom`, pod- vs container-level securityContext, named vs numeric probe port, `labels` vs `commonLabels` in kustomize): must score full. Each question task below has an `alt/qN.sh` run that pins this.
2. **Partial answers lose only their own share** (missing DNS egress loses only the DNS check; `rollout undo` without `--to-revision` loses only the image check): each task has a `mistakes/qN.sh` run with the exact expected score.
3. **Wrong namespace** (resource created in `default`): every check names `-n <ns>` explicitly, so the mistake run in Task 6 creates the Ingress in `default` and expects 0/7 for Q19 checks that need the Ingress.
4. **Check flakiness from timing** (metrics not yet available, pods still pulling, CrashLoop backoff): checks that need running state wait at most 60 s with `kubectl wait`/retry loops, never sleep blindly; Task 7 runs the full grade twice in a row and both must be identical.
5. **Leftover probe pods** after grading (they would show up in the candidate's `kubectl get po -A` and in the next check): every probe uses `--rm` and a dedicated namespace `ckx-check`; Task 7 asserts `kubectl get po -n ckx-check` is empty on all clusters after grading.

---

## File Structure

```
facilitator/assets/exams/ckad/002/
  config.json                     modify: thresholds 66/80/90
  assessment.json                 rewrite: 19 questions
  answers.md                      rewrite: 19 answers + "Common trap" line each
  scripts/setup/q1..q19_setup.sh  rewrite (delete q20_setup.sh)
  scripts/validation/_lib.sh      new: shared helpers, sourced by checks
  scripts/validation/q<N>_s<k>_<slug>.sh   rewrite (delete all old q*_s*.sh)
facilitator/assets/exams/labs.json  modify: ckad-002 entry only
<scratchpad>/ckad002/             not committed (spec §7)
  ckx.sh                          dev harness
  answers/qN.sh  mistakes/qN.sh  alt/qN.sh
```

`<scratchpad>` = `/private/tmp/claude-501/-Users-sen--claude-spares-spare-LKIhnE/39ccdc40-1176-4b93-be0e-0601a7650c43/scratchpad`.

### Shared helper `_lib.sh` (sourced as `. "$(dirname "$0")/_lib.sh"`)

| Function | Behavior |
|---|---|
| `fail <msg…>` | print msg, `exit 1` |
| `probe <cmd…>` | ensure ns `ckx-check`; `kubectl run ckx-probe-$RANDOM -n ckx-check --image=curlimages/curl:8.11.0 --restart=Never --rm -i --quiet --command -- <cmd…>` under `timeout 90`; prints the command's stdout |
| `rollout_ok <deploy> <ns>` | true when `observedGeneration>=generation` and `updatedReplicas == availableReplicas == replicas`; retries every 3 s up to 60 s |
| `pod_ready <pod> <ns>` | `kubectl wait --for=condition=Ready pod/<pod> -n <ns> --timeout=60s` |

### Dev harness `ckx.sh` (scratchpad)

| Command | Behavior |
|---|---|
| `ckx.sh sync` | `tar -C <lab> -cf - scripts \| docker compose exec -T <svc> tar -xf - -C /tmp/exam-assets` for all 3 services, then `chmod +x` |
| `ckx.sh setup <N>` | run `/tmp/exam-assets/scripts/setup/qN_setup.sh` on N's host with its KUBECONFIG |
| `ckx.sh check <N\|all>` | read N's verifications from local `assessment.json` (jq), run each on N's host, print `PASS\|FAIL <weight> <description>` and the script output on FAIL, then `score <got>/<max>` |
| `ckx.sh run <N> <file>` | pipe local shell file into `bash -s` on N's host with its KUBECONFIG |

Host/cluster come from N's `machineHostname` (map above). Run from the repo root.

---

## Task 0: Dev clusters (needs Sen's yes)

**Files:** none in repo.

- [ ] **Step 1:** Ask Sen to confirm Terminate of `6fa77271` (it deletes the clusters they practise on; the report saves the old questions). Stop until yes.
- [ ] **Step 2:** `cp -R exam-reports /Users/sen/Greatest-plan/k8s/CK-X-backups/2026-11-27_ckad-002-rewrite/` → folder exists with the `2026-11-27_0820Z_ckad-002_6fa77271` subfolder.
- [ ] **Step 3:** `curl -s -X POST localhost:30080/facilitator/api/v1/exams/6fa77271-6355-4525-bef0-ff32da1aab47/terminate`; wait until `exams/current` returns none and the report folder has `servers/` for all three hosts.
- [ ] **Step 4:** Start a ckad-002 exam with the **current** image (old questions; only the three clusters matter): POST the labs.json ckad-002 entry to `/facilitator/api/v1/exams` (or start it from the web UI), poll `/exams/<id>/status` until `READY`. Record the id as DEV_ID.
- [ ] **Step 5:** `docker compose exec -T jumphost-3 bash -c 'KUBECONFIG=/home/candidate/.kube/kubeconfig-cluster3 kubectl get nodes'` → Ready.

## Task 1: Foundation (harness, helper, config, skeleton)

**Files:**
- Delete: all `scripts/setup/q*_setup.sh`, all `scripts/validation/q*_s*.sh`
- Create: `scripts/validation/_lib.sh`, `<scratchpad>/ckad002/ckx.sh`
- Modify: `config.json` (`lowScore 66`, `mediumScore 80`, `highScore 90`), `labs.json` ckad-002 entry (name above; description: "Real-exam simulation covering the five CKAD domains at exam weights: Design & Build, Deployment, Observability & Maintenance, Environment/Configuration/Security, Services & Networking. 19 tasks across 3 servers."), `assessment.json` → `{"questions": []}`

**Interfaces:** Produces `_lib.sh` functions and `ckx.sh` commands exactly as tabled above.

- [ ] **Step 1:** Write `_lib.sh` and `ckx.sh`. Add a throwaway check `q0_s1_selftest.sh` (scratchpad only, synced by hand) that runs `probe curl -s -o /dev/null -w '%{http_code}' http://kubernetes.default.svc` and `fail`s unless it prints a 3-digit code.
- [ ] **Step 2:** `ckx.sh sync`, run the selftest on all 3 servers → exits 0, `kubectl get po -n ckx-check` empty afterwards.
- [ ] **Step 3:** Delete old scripts, empty `assessment.json`, edit `config.json` + `labs.json`. `jq . labs.json >/dev/null` passes.
- [ ] **Step 4:** Commit `feat(ckad-002): scaffold real-exam rewrite`.

> Note for config.json: the engine ignores these thresholds (rank is hard-coded ≥60 medium, ≥80 high in `jumphostService.js`). Not changing the engine is a spec non-goal; Claude reports this to Sen instead.

---

## Per-question loop (Tasks 2–6)

For every question N in the task, in order:

1. Write `qN_setup.sh`, its checks, its `assessment.json` entry (id, `namespace`, `machineHostname`, `question`, `concepts`, `verification` with `expectedOutput: "0"`).
2. `ckx.sh sync && ckx.sh setup N && ckx.sh check N` → **`score 0/W`** (every check FAIL).
3. Write `answers/qN.sh` (scratchpad) and the `## Question N` section of `answers.md` (same commands, plus `> Server:` line and one `**Common trap:**` line). `ckx.sh run N answers/qN.sh && ckx.sh check N` → **`score W/W`**.
4. `ckx.sh setup N && ckx.sh run N mistakes/qN.sh && ckx.sh check N` → the score stated in the question's row. Then, where the row lists an alt form: `ckx.sh setup N && ckx.sh run N alt/qN.sh && ckx.sh check N` → **`W/W`**.
5. Re-run `ckx.sh setup N` twice → exits 0 both times (idempotent).

Commit once per task after all its questions pass: `feat(ckad-002): <domain> tasks`.

Weights below are `check-slug:weight`. "Ready" means `rollout_ok`/`pod_ready`.

## Task 2: Design & Build (Q1–Q4, 20%)

**Q1 · ckad9988 · 6% · ns `default`**
- Setup: `rm -rf /opt/course/1`; `docker rm -f sun-cipher`; `docker rmi -f sun-cipher:v1`; `docker pull busybox:1.36`; write `/opt/course/1/image/Dockerfile` (`FROM busybox:1.36`, `ENV SUN_CIPHER_ID=REPLACE_ME`, `COPY run.sh /run.sh`, `CMD ["sh","/run.sh"]`) and `run.sh` (loop: `echo "sun-cipher id: $SUN_CIPHER_ID"; sleep 5`).
- Task text: set `SUN_CIPHER_ID` in the Dockerfile to `5b9c1065-e39d-4a43-a04a-e59bcea3e03f`; build image `sun-cipher:v1` with docker; save it with `docker save` to `/opt/course/1/sun-cipher.tar`; run a detached container named `sun-cipher` from `sun-cipher:v1`; write the container's logs to `/opt/course/1/logs`.
- Checks: `image-env:2` (`docker image inspect sun-cipher:v1` Env contains the ID) · `tar:1` (tar's `manifest.json` RepoTags or `index.json` annotation `io.containerd.image.name` contains `sun-cipher:v1`) · `container:2` (`docker inspect sun-cipher` State.Running true and Config.Image `sun-cipher:v1`) · `logs:1` (file contains `sun-cipher id: 5b9c1065-e39d-4a43-a04a-e59bcea3e03f`).
- Mistake: build without editing the ENV → `0+1+2+0 = 3/6`.

**Q2 · ckad9999 · 5% · ns `cron`**
- Setup: ns; `/opt/course/2/job.yaml` = Job `report`, container `report`, `busybox:1.36`, `sh -c 'echo report generated at $(date)'`.
- Task text: convert it into CronJob `report` in ns `cron`: schedule `*/30 * * * *`, `concurrencyPolicy: Forbid`, `successfulJobsHistoryLimit: 2`, `failedJobsHistoryLimit: 1`, Job `activeDeadlineSeconds: 30`, `backoffLimit: 2`; save the manifest to `/opt/course/2/cronjob.yaml` and create it; then create Job `report-manual` from the CronJob and make sure it completes.
- Checks: `schedule:1` (schedule + concurrencyPolicy) · `history:1` · `job-limits:1` (`.spec.jobTemplate.spec.activeDeadlineSeconds==30`, `backoffLimit==2`) · `file:1` (`kubectl create --dry-run=client -f /opt/course/2/cronjob.yaml -o jsonpath='{.kind}/{.metadata.name}'` = `CronJob/report`) · `manual-job:1` (Job `report-manual` `.status.succeeded>=1`, wait ≤60 s).
- Mistake: forget `report-manual` → `4/5`.

**Q3 · ckad9977 · 5% · ns `logging`**
- Setup: Deployment `logger`, 1 replica, container `app` `busybox:1.36`: `mkdir -p /var/log/app; while true; do echo "$(date) order processed" >> /var/log/app/app.log; sleep 2; done`. No volumes.
- Task text: add sidecar container `log-shipper` (`busybox:1.36`, command `tail -F /var/log/app/app.log`) sharing an `emptyDir` volume named `logs` mounted at `/var/log/app` in both containers.
- Checks: `sidecar:1` (container or initContainer with `restartPolicy: Always` named `log-shipper`, image `busybox:1.36`) · `shared-volume:1` (one `emptyDir` volume mounted at `/var/log/app` by `app` and `log-shipper`) · `ready:1` · `logs:2` (`kubectl logs deploy/logger -c log-shipper --tail=5` contains `order processed`, retry ≤30 s).
- Mistake: sidecar without the volume → `1+0+1+0 = 2/5`. Alt: native sidecar (initContainer, `restartPolicy: Always`) → `5/5`.

**Q4 · ckad9999 · 4% · ns `catalog`**
- Setup: Deployment `catalog`, 1 replica, container `web` `nginx:1.25-alpine`.
- Task text: create PVC `catalog-data` (1Gi, `ReadWriteOnce`, storageClass `local-path`); mount it at `/usr/share/nginx/html` in container `web`; add initContainer `seed` (`busybox:1.36`) that mounts the same PVC at `/data` and runs `sh -c 'echo "catalog ready" > /data/index.html'`.
- Checks: `pvc:1` (spec values and phase `Bound`, wait ≤60 s) · `mount:1` · `init:1` (name, image, mount `/data` of the claim) · `served:1` (Ready, and `kubectl exec deploy/catalog -c web -- wget -qO- http://localhost` = `catalog ready`).
- Mistake: init container without the PVC mount → `1+1+0+0 = 2/4`.

## Task 3: Deployment (Q5–Q8, 20%)

**Q5 · ckad9988 · 6% · ns `api`**
- Setup: Deployment `api`, 3 replicas, container `api`; apply with `nginx:1.25-alpine`, then `kubectl set image` to `nginx:1.26-alpine`, then to `nginx:1.99-broken` (3 revisions, no waits needed).
- Task text: the latest rollout of Deployment `api` is broken. Roll back to the revision that uses `nginx:1.25-alpine`. Set the strategy to `RollingUpdate` with `maxSurge: 1`, `maxUnavailable: 0`. The rollout must be complete.
- Checks: `image:2` · `rollout:2` (3/3 updated+available) · `strategy:2`.
- Mistake: plain `kubectl rollout undo` (→ 1.26) + strategy → `0+2+2 = 4/6`.

**Q6 · ckad9999 · 5% · ns `canary`**
- Setup: Deployment `web-v1` (4 replicas, labels/selector `app=web,version=v1`, `nginx:1.25-alpine`); Service `web` selector `app=web`, port 80.
- Task text: create Deployment `web-v2` (`nginx:1.26-alpine`) so that Service `web` sends about 20% of traffic to it: 5 pods behind `web` in total. Do not change Service `web` or Deployment `web-v1`.
- Checks: `v2:2` (1 replica, Ready, image) · `endpoints:2` (`web` has 5 ready addresses, one of them a `web-v2` pod) · `unchanged:1` (`web-v1` replicas 4 and Service selector exactly `{"app":"web"}` **and** `web-v2` exists).
- Mistake: `web-v2` with label `app=web-v2` → `2+0+1 = 3/5`.

**Q7 · ckad9977 · 5% · ns `helm-apps`**
- Setup: `helm create` charts `shop` (0.1.0 and 0.2.0), `blog` (0.1.0), `internal` (0.1.0), each with `image.tag: 1.25-alpine`; `helm package` into `/srv/charts`; `helm repo index`; kill any old server on 8879, start `setsid nohup python3 -m http.server 8879 --bind 127.0.0.1 --directory /srv/charts >/var/log/helm-repo.log 2>&1 </dev/null &`; `helm repo add course http://127.0.0.1:8879 --force-update`; install `internal-v1` (course/internal), `shop` (course/shop 0.1.0), `legacy-api` (course/blog) in `helm-apps`; then flip `legacy-api` to `pending-install` by rewriting its release Secret with python3 (k8s base64 → helm base64 → gunzip → JSON `info.status="pending-install"` → reverse; label `status=pending-install`). Confirm with `helm ls -n helm-apps --pending`.
- Task text (repo `course` is already added): 1) delete release `internal-v1`; 2) upgrade release `shop` to chart version `0.2.0`; 3) install release `blog` from `course/blog` with `replicaCount=2`; 4) one release in `helm-apps` is stuck in `pending-install`, find and delete it.
- Checks: `internal-gone:1` · `shop-upgraded:1` (`helm ls -n helm-apps -o json` shop chart `shop-0.2.0`, status deployed) · `blog:2` (release deployed, Deployment `blog` 2/2 Ready) · `stuck-gone:1` (`legacy-api` absent from `helm ls -a`).
- Mistake: skip step 4 (only `helm ls` without `-a`) → `4/5`.

**Q8 · ckad9988 · 4% · ns `inv-prod`**
- Setup: ns only (nothing applied). `/opt/course/8/base/` = `kustomization.yaml` (resources: deployment.yaml, service.yaml), Deployment `inventory` (1 replica, `nginx:1.25-alpine`, `app=inventory`), Service `inventory`. `/opt/course/8/overlays/prod/kustomization.yaml` = `resources: [../../base]`, `namespace: inv-prod`. Store `sha256sum` of the base files in `/var/lib/ckx/q8-base.sha256`.
- Task text: edit **only** the `prod` overlay so that the image is `nginx:1.26-alpine`, every resource has label `env: prod`, and Deployment `inventory` has 3 replicas; apply it with `kubectl apply -k /opt/course/8/overlays/prod`.
- Checks: `image:1` · `label:1` (Deployment and Service metadata `env=prod`) · `replicas:1` (3/3 Ready) · `base-intact:1` (base sha256 matches **and** `kubectl kustomize /opt/course/8/overlays/prod` renders `env: prod`).
- Mistake: edit base `deployment.yaml` instead of overlay → `1+0+1+0 = 2/4` (label missing on Service, base changed). Alt: `labels:` with `includeSelectors: false` and a replicas patch instead of `commonLabels`/`replicas:` → `4/4`.

## Task 4: Observability & Maintenance (Q9–Q11, 15%)

**Q9 · ckad9977 · 5% · ns `checkout`**
- Setup: Deployment `checkout`, 2 replicas, container `web` `nginx:1.25-alpine` port 80, readinessProbe httpGet `/healthz` port 8080.
- Task text: fix the readiness probe to httpGet path `/` port `80`, `periodSeconds: 5`; add a liveness probe tcpSocket port `80`, `initialDelaySeconds: 10`, `periodSeconds: 15`.
- Checks: `readiness:1` (path `/`, port 80 or a named port that resolves to 80, period 5) · `liveness:2` · `ready:2` (2/2).
- Mistake: liveness httpGet `/` instead of tcpSocket → `1+0+2 = 3/5`. Alt: named port `http` → `5/5`.

**Q10 · ckad9999 · 7% · ns `kitchen`**
- Setup: bare pods `fridge`, `sink`, `stove`, `mixer` (`busybox:1.36`, `sleep 1d`) and `oven` (`busybox:1.36`, command `sh -c 'test -f /etc/oven/temperature || { echo "ERROR: /etc/oven/temperature not found"; exit 1; }; echo "heating to $(cat /etc/oven/temperature)"; sleep 1d'`, ConfigMap `oven-config` mounted at `/etc/oven`). `oven-config` has key `temprature: "180"` (typo).
- Task text: 1) one pod in `kitchen` is not running: write its name to `/opt/course/10/pod.txt`; 2) write the error line it logs to `/opt/course/10/error.txt`; 3) write the output of `kubectl top pod -n kitchen --sort-by=memory` to `/opt/course/10/top.txt`; 4) fix the configuration so that pod runs. Do not change the pod's command.
- Checks: `pod-file:1` (trimmed = `oven`) · `error-file:2` (contains `ERROR: /etc/oven/temperature not found`) · `top-file:2` (contains `MEMORY` and the names `fridge sink stove mixer`; order not checked) · `fixed:2` (`oven` Ready and its command unchanged from setup).
- Mistake: change the pod command to `sleep 1d` → `5/7`.

**Q11 · ckad9988 · 3% · ns `ledger`**
- Setup: `/opt/course/11/deploy.yaml` (Deployment `ledger`, `apps/v1beta1`, no selector, `nginx:1.25-alpine`, requests cpu 50m) and `/opt/course/11/hpa.yaml` (HPA `ledger`, `autoscaling/v2beta2`, target Deployment `ledger`, min 1, max 3, cpu averageUtilization 70).
- Task text: both manifests use API versions removed from Kubernetes. Update the files in place to current versions and create both objects in ns `ledger`.
- Checks: `deploy:1` (Deployment `ledger` Ready) · `hpa:1` (scaleTargetRef Deployment/ledger, min 1, max 3, cpu 70) · `files:1` (both files apply with `kubectl apply --dry-run=server -n ledger -f`).
- Mistake: fix only the HPA file → `1/3`.

## Task 5: Environment, Configuration & Security (Q12–Q16, 25%)

**Q12 · ckad9999 · 7% · ns `billing`**
- Setup: Deployment `billing`, container `app` `nginx:1.25-alpine`; `/opt/course/12/app.properties` = `currency=EUR` / `invoice.prefix=INV-` / `retry.max=3`.
- Task text: create ConfigMap `billing-config` from that file (key `app.properties`); create Secret `billing-db` with `DB_USER=billing`, `DB_PASS=b1ll1ng-s3cret`; in container `app` mount the Secret at `/etc/db` (read-only), expose key `DB_PASS` as env `DB_PASS`, mount the ConfigMap at `/etc/app`.
- Checks: `configmap:1` · `secret:1` · `secret-mount:1` · `env:1` (`valueFrom.secretKeyRef` billing-db/DB_PASS **or** `envFrom.secretRef` billing-db) · `cm-mount:1` · `runtime:2` (Ready; in pod `/etc/app/app.properties` has `currency=EUR`, `/etc/db/DB_USER` = `billing`, `printenv DB_PASS` = value).
- Mistake: env `DB_PASS` as a plain `value:` instead of from the Secret → `6/7` (only `env` lost). Alt: `envFrom` → `7/7`.

**Q13 · ckad9977 · 5% · ns `vault`**
- Setup: Deployment `vault-agent`, container `agent` `busybox:1.36` `sleep 1d`.
- Task text: run as user `1000`, `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, drop `ALL` capabilities, read-only root filesystem.
- Checks: `user:1` (effective runAsUser 1000 + runAsNonRoot, container value overrides pod value) · `ape:1` · `caps:1` · `rofs:1` · `runtime:1` (Ready and `id -u` in pod = 1000).
- Mistake: only `runAsUser`/`runAsNonRoot` at pod level, nothing at container level → `user+runtime = 2/5`. Alt: runAsUser/runAsNonRoot at pod level, rest at container → `5/5`.

**Q14 · ckad9988 · 6% · ns `reports`**
- Setup: Deployment `reporter`, container `reporter` `curlimages/curl:8.11.0`, loop every 5 s: curl `https://kubernetes.default.svc/api/v1/namespaces/reports/pods` with the mounted SA token and CA, print the response's first `"kind"` and `"message"` fields. Uses SA `default` → logs show `Status` + forbidden.
- Task text: create ServiceAccount `reporter`, Role `pod-reader` (get, list, watch on pods), RoleBinding `reporter-pod-reader`; make Deployment `reporter` use the ServiceAccount; write the output of `kubectl auth can-i list pods -n reports --as=system:serviceaccount:reports:reporter` to `/opt/course/14/can-i.txt`.
- Checks: `sa:1` (SA exists, pod template `serviceAccountName: reporter`, Ready) · `rbac-scope:2` (`auth can-i` get/list/watch pods = yes **and** delete pods = no **and** list secrets = no) · `objects:1` (Role `pod-reader` + RoleBinding `reporter-pod-reader` binding it to the SA) · `logs:1` (current pod's last 3 log lines contain `PodList`, retry ≤30 s) · `file:1` (trimmed = `yes`).
- Mistake: bind ClusterRole `edit` instead → `sa+logs+file = 3/6`.

**Q15 · ckad9977 · 4% · ns `quota`**
- Setup: ResourceQuota `compute-quota` (requests.cpu 1, requests.memory 1Gi, limits.cpu 2, limits.memory 2Gi, pods 4); LimitRange `container-limits` (Container max cpu 500m / memory 512Mi, min 50m / 64Mi); Deployment `batch`, 2 replicas, container `worker` `busybox:1.36` `sleep 1d`, requests = limits = cpu 1 / memory 1Gi (rejected by max → no pods). Verify in setup testing that no pod exists.
- Task text: set container `worker` requests cpu `100m` memory `128Mi`, limits cpu `250m` memory `256Mi`; both replicas must run. Do not change the ResourceQuota or LimitRange.
- Checks: `requests:1` · `limits:1` · `running:2` (2/2 Ready **and** quota + LimitRange spec unchanged).
- Mistake: delete the LimitRange and keep old values → `0/4`.

**Q16 · ckad9999 · 3% · ns `ops`**
- Setup: CRD `backups.stable.example.com` (group `stable.example.com`, version `v1`, kind `Backup`, plural `backups`, shortName `bkp`, namespaced; schema `spec.schedule` string, `spec.retentionDays` integer ≥1, `spec.target` string; required `schedule`, `target`); ns `ops`.
- Task text: create a `Backup` named `nightly` in `ops` with schedule `0 2 * * *`, retentionDays `7`, target `billing-db`; write the CRD's short name to `/opt/course/16/shortname.txt`.
- Checks: `cr:2` · `shortname:1` (trimmed = `bkp`).
- Mistake: CR with `target: billing` (wrong value) → `1/3`.

## Task 6: Services & Networking (Q17–Q19, 20%)

**Q17 · ckad9988 · 7% · ns `netpol`**
- Setup: pods `frontend` (`busybox:1.36` `sleep 1d`, `app=frontend`), `api` (`nginx:1.25-alpine` listening 8080 via ConfigMap `default.conf`, `app=api`), `db` (`postgres:16-alpine`, `POSTGRES_PASSWORD=ckx`, `app=db`); Services `api:8080`, `db:5432`. Policies: `default-deny` (all pods, Ingress+Egress), `allow-frontend-egress` (app=frontend, egress all), `allow-db-from-api` (app=db, ingress from app=api on 5432).
- Task text: create NetworkPolicy `api-policy` for pods `app=api`: ingress only from `app=frontend` on TCP 8080; egress only to `app=db` on TCP 5432 and DNS (UDP+TCP 53).
- Checks: `selects-api:1` (`api-policy` exists, podSelector matches pod `api`) · `ingress:3` (`kubectl exec frontend -- wget -qO- -T 3 http://api:8080` succeeds **and** `probe` to the api pod IP:8080 from `ckx-check` fails) · `egress:2` (`kubectl exec api -- nc -z -w 3 <db pod IP> 5432` succeeds **and** `nc -z -w 3 <kubernetes Service IP> 443` fails) · `dns:1` (`kubectl exec api -- nslookup kubernetes.default` succeeds).
- Mistake: omit DNS egress → `6/7`. Mistake 2: `ingress: [{}]` → `1+0+2+1 = 4/7`.

**Q18 · ckad9977 · 6% · ns `store`**
- Setup: Deployment `store` (2 replicas, `nginx:1.25-alpine`, labels `app=store,tier=web`); Service `store` selector `app=shop`, port 80, targetPort 8080 (both wrong).
- Task text: fix Service `store` so it routes to the `store` pods on their port 80; create NodePort Service `store-np` for the same pods, port 80, nodePort `30080`.
- Checks: `endpoints:2` (`store` has 2 ready addresses on port 80) · `clusterip:1` (`probe curl -s http://store.store` contains `Welcome to nginx`) · `nodeport:1` (`store-np` type NodePort, nodePort 30080, port 80) · `nodeport-curl:2` (`probe curl -s http://<node InternalIP>:30080` contains `Welcome to nginx`).
- Mistake: fix the selector but keep targetPort 8080, create `store-np` correctly → `0+0+1+2 = 3/6`.

**Q19 · ckad9999 · 7% · ns `shop`**
- Setup: Deployments+Services `web` (port 80, nginx returns `web-ok` for every path) and `api` (port 8080, nginx returns `api-ok` for every path), configs via ConfigMaps.
- Task text: create Ingress `shop`, ingressClassName `traefik`, host `shop.local`: path `/api` (Prefix) → Service `api` port 8080, path `/` (Prefix) → Service `web` port 80.
- Checks: `class-host:1` · `paths:2` (both rules, pathType Prefix, right backends) · `curl-api:2` (`probe curl -s -H 'Host: shop.local' http://traefik.kube-system.svc.cluster.local/api/orders` = `api-ok`, retry ≤30 s) · `curl-web:2` (same for `/` = `web-ok`).
- Mistake: Ingress in ns `default` → `0/7`. Mistake 2: pathType `Exact` for `/api` → `1+0+0+2 = 3/7`.

## Task 7: Rebuild, end-to-end, commit

- [ ] **Step 1:** Sum check: `jq '[.questions[].verification[].weightage|tonumber]|add' assessment.json` = 100; per-question sums = 6,5,5,4,6,5,5,4,5,7,3,7,5,6,4,3,7,6,7; domain sums 20/20/15/25/20.
- [ ] **Step 2:** Terminate DEV_ID (API). Move its report folder from `exam-reports/` to `/Users/sen/Greatest-plan/k8s/CK-X-backups/2026-11-27_ckad-002-rewrite/dev-runs/`.
- [ ] **Step 3:** `docker compose build facilitator && docker compose up -d facilitator`; `curl -s localhost:30080/facilitator/api/v1/assessments` lists the new ckad-002 name.
- [ ] **Step 4:** Create a fresh ckad-002 exam, wait `READY`; record setup duration (from create to READY).
- [ ] **Step 5:** POST `/exams/<id>/evaluate`, wait, GET result → **≤2/100** (design target 0).
- [ ] **Step 6:** Run all `answers/qN.sh` in order, evaluate → **100/100**. Evaluate again → identical result. `kubectl get po -n ckx-check` empty on all 3 clusters.
- [ ] **Step 7:** Mistake round: `ckx.sh setup` + `mistakes/qN.sh` for Q3, Q5, Q12, Q17, Q19; evaluate; each loses exactly its stated share, everything else full.
- [ ] **Step 8:** Open the exam in the web UI (localhost:30080) once: question text shows weight + host lines, answers page renders.
- [ ] **Step 9:** Terminate the test exam; move its report folder to the same `dev-runs/` backup folder.
- [ ] **Step 10:** Commit `feat(ckad-002): real-exam simulation rewrite` (assessment, scripts, answers, config, labs.json). Report to Sen: scores of steps 5–7, setup duration, the engine-threshold note.
