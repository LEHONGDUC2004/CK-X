#!/bin/bash
# Q8: local Helm repo "course" with three versions of chart ingress-lite.
kubectl delete namespace edge --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace edge >/dev/null
pkill -f 'http.server 8879' >/dev/null 2>&1
rm -rf /srv/charts /tmp/ckx-q8 /opt/course/8 && mkdir -p /srv/charts /tmp/ckx-q8 /opt/course/8 && cd /tmp/ckx-q8 || exit 1
for v in 1.0.0 1.1.0 1.2.0; do
    rm -rf ingress-lite && helm create ingress-lite >/dev/null
    sed -i -e "s/^version: .*/version: $v/" -e 's/^appVersion: .*/appVersion: "1.25-alpine"/' ingress-lite/Chart.yaml
    sed -i 's/^  tag: .*/  tag: "1.25-alpine"/' ingress-lite/values.yaml
    helm package ingress-lite -d /srv/charts >/dev/null
done
helm repo index /srv/charts --url http://127.0.0.1:8879
setsid nohup python3 -m http.server 8879 --bind 127.0.0.1 --directory /srv/charts >/var/log/helm-repo.log 2>&1 </dev/null &
for _ in $(seq 1 20); do curl -sf http://127.0.0.1:8879/index.yaml >/dev/null && break; sleep 0.5; done
helm repo remove course >/dev/null 2>&1
helm repo add course http://127.0.0.1:8879 >/dev/null && helm repo update course >/dev/null
rm -rf /tmp/ckx-q8
exit 0
