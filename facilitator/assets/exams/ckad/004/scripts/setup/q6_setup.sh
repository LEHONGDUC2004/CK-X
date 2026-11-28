#!/bin/bash
# Q6: local Helm repo "course" on 127.0.0.1:8879, release web (rev 1, defaults), release old-cache marked failed.
NS=web-apps
kubectl delete namespace $NS --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace $NS >/dev/null
pkill -f 'http.server 8879' >/dev/null 2>&1
rm -rf /srv/charts /tmp/ckx-q6 /opt/course/6 && mkdir -p /srv/charts /tmp/ckx-q6 /opt/course/6 && cd /tmp/ckx-q6 || exit 1
for c in webapp cache; do
    helm create $c >/dev/null
    sed -i -e 's/^version: .*/version: 0.1.0/' -e 's/^appVersion: .*/appVersion: "1.25-alpine"/' $c/Chart.yaml
    helm package $c -d /srv/charts >/dev/null
done
helm repo index /srv/charts --url http://127.0.0.1:8879
setsid nohup python3 -m http.server 8879 --bind 127.0.0.1 --directory /srv/charts >/var/log/helm-repo.log 2>&1 </dev/null &
for _ in $(seq 1 20); do curl -sf http://127.0.0.1:8879/index.yaml >/dev/null && break; sleep 0.5; done
helm repo remove course >/dev/null 2>&1
helm repo add course http://127.0.0.1:8879 >/dev/null && helm repo update course >/dev/null
cat > /opt/course/6/values.yaml <<'YAML'
replicaCount: 4
podLabels:
  tier: frontend
YAML
helm install web course/webapp -n $NS >/dev/null
helm install old-cache course/cache -n $NS >/dev/null
# Mark old-cache as failed (as if its install had timed out)
python3 - <<'PY'
import base64, gzip, json, subprocess
name, ns = "sh.helm.release.v1.old-cache.v1", "web-apps"
s = json.loads(subprocess.check_output(["kubectl", "get", "secret", name, "-n", ns, "-o", "json"]))
rel = json.loads(gzip.decompress(base64.b64decode(base64.b64decode(s["data"]["release"]))))
rel["info"]["status"] = "failed"
rel["info"]["description"] = "Release \"old-cache\" failed: context deadline exceeded"
enc = base64.b64encode(gzip.compress(json.dumps(rel).encode()))
s["data"]["release"] = base64.b64encode(enc).decode()
s["metadata"]["labels"]["status"] = "failed"
for k in ("resourceVersion", "uid", "creationTimestamp", "managedFields"):
    s["metadata"].pop(k, None)
subprocess.run(["kubectl", "replace", "-f", "-"], input=json.dumps(s).encode(), check=True, stdout=subprocess.DEVNULL)
PY
rm -rf /tmp/ckx-q6
exit 0
