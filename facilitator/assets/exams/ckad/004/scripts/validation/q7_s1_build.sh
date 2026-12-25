#!/bin/bash
. "$(dirname "$0")/_lib.sh"
(cd /opt/course/7/base 2>/dev/null && sha256sum -c --quiet /var/lib/ckx/q7-base.sha >/dev/null 2>&1) || fail "the base in /opt/course/7/base was changed"
o=/opt/course/7/overlays/prod
[[ -f $o/kustomization.yaml || -f $o/kustomization.yml || -f $o/Kustomization ]] || fail "no kustomization file in $o"
b=$(kubectl kustomize $o 2>&1) || fail "kubectl kustomize $o fails: ${b//$'\n'/ }"
[[ -s /opt/course/7/prod.yaml ]] || fail "/opt/course/7/prod.yaml does not exist"
diff -B <(printf '%s\n' "$b") /opt/course/7/prod.yaml >/dev/null || fail "/opt/course/7/prod.yaml is not the output of kubectl kustomize $o"
[[ $(grep -c '^  namespace: catalog-prod$' <<<"$b") -ge 3 ]] || fail "the overlay does not set namespace catalog-prod on all objects"
