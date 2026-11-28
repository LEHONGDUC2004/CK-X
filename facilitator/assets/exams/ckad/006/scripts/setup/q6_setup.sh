#!/bin/bash
# Q6: local Helm repo "course" with chart webapp 0.1.0.
kubectl delete namespace promo --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace promo >/dev/null
pkill -f 'http.server 8879' >/dev/null 2>&1
rm -rf /srv/charts /tmp/ckx-q6 /opt/course/6 && mkdir -p /srv/charts /tmp/ckx-q6 /opt/course/6 && cd /tmp/ckx-q6 || exit 1
helm create webapp >/dev/null
sed -i -e 's/^version: .*/version: 0.1.0/' -e 's/^appVersion: .*/appVersion: "1.25-alpine"/' webapp/Chart.yaml
helm package webapp -d /srv/charts >/dev/null
helm repo index /srv/charts --url http://127.0.0.1:8879
setsid nohup python3 -m http.server 8879 --bind 127.0.0.1 --directory /srv/charts >/var/log/helm-repo.log 2>&1 </dev/null &
for _ in $(seq 1 20); do curl -sf http://127.0.0.1:8879/index.yaml >/dev/null && break; sleep 0.5; done
helm repo remove course >/dev/null 2>&1
helm repo add course http://127.0.0.1:8879 >/dev/null && helm repo update course >/dev/null
rm -rf /tmp/ckx-q6
exit 0
