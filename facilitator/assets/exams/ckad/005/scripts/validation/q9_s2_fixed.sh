#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy importer -n importer -o json 2>/dev/null) || fail "Deployment importer not found in namespace importer"
jq -e '.spec.template.spec.containers[0] | any(.env[]?; .name=="SOURCE_URL" and .valueFrom.configMapKeyRef.name=="importer-config" and .valueFrom.configMapKeyRef.key=="SOURCE_URL") or any(.envFrom[]?; .configMapRef.name=="importer-config")' <<<"$d" >/dev/null \
    || fail "SOURCE_URL does not come from ConfigMap importer-config"
rollout_ok importer importer || fail "Deployment importer is not fully rolled out"
p=$(live_pods importer importer | head -1)
kubectl logs "$p" -n importer 2>/dev/null | grep -q 'import ok from s3://bucket/data' || fail "Pod $p does not log 'import ok from s3://bucket/data'"
