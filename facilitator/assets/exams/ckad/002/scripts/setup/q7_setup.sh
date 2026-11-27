#!/bin/bash
# Q7: local Helm repo "course" served on 127.0.0.1:8879, three releases, one stuck in pending-install.
NS=helm-apps
kubectl delete namespace $NS --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace $NS >/dev/null
pkill -f 'http.server 8879' >/dev/null 2>&1
rm -rf /srv/charts /tmp/ckx-q7 && mkdir -p /srv/charts /tmp/ckx-q7 && cd /tmp/ckx-q7 || exit 1
mk() { # mk CHART VERSION TAG
    rm -rf "$1" && helm create "$1" >/dev/null
    sed -i -e "s/^version: .*/version: $2/" -e "s/^appVersion: .*/appVersion: \"$3\"/" "$1/Chart.yaml"
    sed -i "s/^  tag: .*/  tag: \"$3\"/" "$1/values.yaml"
    helm package "$1" -d /srv/charts >/dev/null
}
mk shop 0.1.0 1.25-alpine
mk shop 0.2.0 1.26-alpine
mk blog 0.1.0 1.25-alpine
mk internal 0.1.0 1.25-alpine
helm repo index /srv/charts --url http://127.0.0.1:8879
setsid nohup python3 -m http.server 8879 --bind 127.0.0.1 --directory /srv/charts >/var/log/helm-repo.log 2>&1 </dev/null &
for _ in $(seq 1 20); do curl -sf http://127.0.0.1:8879/index.yaml >/dev/null && break; sleep 0.5; done
helm repo remove course >/dev/null 2>&1
helm repo add course http://127.0.0.1:8879 >/dev/null && helm repo update course >/dev/null
helm install internal-v1 course/internal -n $NS >/dev/null
helm install shop course/shop --version 0.1.0 -n $NS >/dev/null
helm install legacy-api course/blog -n $NS >/dev/null
# Mark legacy-api as stuck in pending-install (as if the install had been interrupted)
python3 - <<'PY'
import base64, gzip, json, subprocess
name, ns = "sh.helm.release.v1.legacy-api.v1", "helm-apps"
s = json.loads(subprocess.check_output(["kubectl", "get", "secret", name, "-n", ns, "-o", "json"]))
rel = json.loads(gzip.decompress(base64.b64decode(base64.b64decode(s["data"]["release"]))))
rel["info"]["status"] = "pending-install"
enc = base64.b64encode(gzip.compress(json.dumps(rel).encode()))
s["data"]["release"] = base64.b64encode(enc).decode()
s["metadata"]["labels"]["status"] = "pending-install"
for k in ("resourceVersion", "uid", "creationTimestamp", "managedFields"):
    s["metadata"].pop(k, None)
subprocess.run(["kubectl", "replace", "-f", "-"], input=json.dumps(s).encode(), check=True, stdout=subprocess.DEVNULL)
PY
rm -rf /tmp/ckx-q7
exit 0
