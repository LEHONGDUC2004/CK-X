#!/bin/bash
. "$(dirname "$0")/_lib.sh"
(cd /opt/course/6/base 2>/dev/null && sha256sum -c --quiet /var/lib/ckx/q6-base.sha >/dev/null 2>&1) || fail "the base in /opt/course/6/base was changed"
[[ -f /opt/course/6/prod/kustomization.yaml ]] || fail "/opt/course/6/prod/kustomization.yaml not found"
kubectl kustomize /opt/course/6/prod >/dev/null 2>&1 || fail "kubectl kustomize /opt/course/6/prod fails"
