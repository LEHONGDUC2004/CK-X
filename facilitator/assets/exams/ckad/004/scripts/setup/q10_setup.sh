#!/bin/bash
# Q10: Pod vault-agent; its uid is kept outside /opt/course to detect a replaced Pod.
kubectl delete namespace debugging --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace debugging >/dev/null
rm -rf /opt/course/10 && mkdir -p /opt/course/10 /var/lib/ckx
kubectl -n debugging run vault-agent --image=nginx:1.25-alpine --labels=app=vault-agent --overrides='{"spec":{"containers":[{"name":"app","image":"nginx:1.25-alpine"}]}}' >/dev/null
kubectl -n debugging wait --for=condition=Ready pod/vault-agent --timeout=90s >/dev/null 2>&1
kubectl -n debugging get pod vault-agent -o jsonpath='{.metadata.uid}' > /var/lib/ckx/q10.uid
exit 0
