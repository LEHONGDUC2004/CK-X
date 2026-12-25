#!/bin/bash
. "$(dirname "$0")/_lib.sh"
(cd /opt/course/6/base 2>/dev/null && sha256sum -c --quiet /var/lib/ckx/q6-base.sha >/dev/null 2>&1) || fail "the base in /opt/course/6/base was changed"
[[ -f /opt/course/6/prod/kustomization.yaml ]] || fail "/opt/course/6/prod/kustomization.yaml not found"
r=$(kubectl kustomize /opt/course/6/prod 2>/dev/null) || fail "kubectl kustomize /opt/course/6/prod fails"
kubectl create --dry-run=client -o json -f - <<<"$r" 2>/dev/null | jq -es 'map(if .kind=="List" then .items[] else . end)
  | all(.[]; .metadata.labels.env=="prod" and .metadata.namespace=="stats6")
  and any(.[]; .kind=="Deployment" and .spec.replicas==2 and .spec.template.spec.containers[0].image=="nginx:1.26-alpine")' >/dev/null \
    || fail "the prod kustomization does not render env=prod, namespace stats6, 2 replicas and nginx:1.26-alpine"
