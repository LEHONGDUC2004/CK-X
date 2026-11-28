#!/bin/bash
# Q6: local Helm repo; three releases in three namespaces, team-b/payments on api-0.1.0 with custom values.
for ns in team-a team-b team-c; do kubectl delete namespace $ns --ignore-not-found --wait=true >/dev/null 2>&1; kubectl create namespace $ns >/dev/null; done
pkill -f 'http.server 8879' >/dev/null 2>&1
rm -rf /srv/charts /tmp/ckx-q6 && mkdir -p /srv/charts /tmp/ckx-q6 && cd /tmp/ckx-q6 || exit 1
mk() { # mk CHART VERSION TAG
    rm -rf "$1" && helm create "$1" >/dev/null
    sed -i -e "s/^version: .*/version: $2/" -e "s/^appVersion: .*/appVersion: \"$3\"/" "$1/Chart.yaml"
    helm package "$1" -d /srv/charts >/dev/null
}
mk api 0.1.0 1.25-alpine
mk api 0.2.0 1.26-alpine
mk web 0.1.0 1.25-alpine
helm repo index /srv/charts --url http://127.0.0.1:8879
setsid nohup python3 -m http.server 8879 --bind 127.0.0.1 --directory /srv/charts >/var/log/helm-repo.log 2>&1 </dev/null &
for _ in $(seq 1 20); do curl -sf http://127.0.0.1:8879/index.yaml >/dev/null && break; sleep 0.5; done
helm repo remove course >/dev/null 2>&1
helm repo add course http://127.0.0.1:8879 >/dev/null && helm repo update course >/dev/null
helm install api-a course/api --version 0.2.0 -n team-a >/dev/null
helm install payments course/api --version 0.1.0 -n team-b --set replicaCount=2 --set podLabels.team=payments >/dev/null
helm install web course/web -n team-c >/dev/null
rm -rf /tmp/ckx-q6
exit 0
