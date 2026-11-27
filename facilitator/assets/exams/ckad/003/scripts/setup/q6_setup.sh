#!/bin/bash
# Q6: a Helm chart in a local directory.
kubectl delete namespace web --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace web >/dev/null
rm -rf /opt/course/6 && mkdir -p /opt/course/6 && cd /opt/course/6 || exit 1
helm create webapp >/dev/null && mv webapp chart
sed -i 's/^appVersion: .*/appVersion: "1.25-alpine"/' chart/Chart.yaml
sed -i 's/^  tag: .*/  tag: "1.25-alpine"/' chart/values.yaml
exit 0
