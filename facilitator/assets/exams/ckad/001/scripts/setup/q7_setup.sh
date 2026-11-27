#!/bin/bash
# Q7: local Helm repo "course"; release metrics upgraded to a broken chart version.
NS=monitoring
kubectl delete namespace $NS --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace $NS >/dev/null
pkill -f 'http.server 8879' >/dev/null 2>&1
rm -rf /srv/charts /tmp/ckx-q7 /opt/course/7 && mkdir -p /srv/charts /tmp/ckx-q7 /opt/course/7 && cd /tmp/ckx-q7 || exit 1
mk() { # mk CHART VERSION TAG
    rm -rf "$1" && helm create "$1" >/dev/null
    sed -i -e "s/^version: .*/version: $2/" -e "s/^appVersion: .*/appVersion: \"$3\"/" "$1/Chart.yaml"
    sed -i "s/^  tag: .*/  tag: \"$3\"/" "$1/values.yaml"
    helm package "$1" -d /srv/charts >/dev/null
}
mk metrics 0.1.0 1.25-alpine
mk metrics 0.2.0 0.0-missing
mk cache 0.1.0 1.25-alpine
helm repo index /srv/charts --url http://127.0.0.1:8879
setsid nohup python3 -m http.server 8879 --bind 127.0.0.1 --directory /srv/charts >/var/log/helm-repo.log 2>&1 </dev/null &
for _ in $(seq 1 20); do curl -sf http://127.0.0.1:8879/index.yaml >/dev/null && break; sleep 0.5; done
helm repo remove course >/dev/null 2>&1
helm repo add course http://127.0.0.1:8879 >/dev/null && helm repo update course >/dev/null
helm install metrics course/metrics --version 0.1.0 -n $NS >/dev/null
helm upgrade metrics course/metrics --version 0.2.0 -n $NS >/dev/null
printf 'replicaCount: 2\npodLabels:\n  tier: cache\n' > /opt/course/7/values.yaml
rm -rf /tmp/ckx-q7
exit 0
