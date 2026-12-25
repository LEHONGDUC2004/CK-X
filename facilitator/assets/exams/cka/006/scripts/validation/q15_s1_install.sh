#!/bin/bash
. "$(dirname "$0")/_lib.sh"
md5sum --status -c /opt/course/15/.base.md5 || fail "the base in /opt/course/15/operator was changed"
r=$(kubectl kustomize /opt/course/15/install 2>/dev/null) || fail "/opt/course/15/install does not build"
[[ $(yq 'select(.kind=="Deployment" and .metadata.name=="tenant-operator") | .metadata.namespace' <<<"$r") == tenants15 ]] || fail "/opt/course/15/install does not put Deployment tenant-operator into namespace tenants15"
kubectl get crd tenants.ops.example.com >/dev/null 2>&1 || fail "the CustomResourceDefinition is not installed"
rollout_ok tenant-operator tenants15 || fail "Deployment tenant-operator does not run in namespace tenants15"
