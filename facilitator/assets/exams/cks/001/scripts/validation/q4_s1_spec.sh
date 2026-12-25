#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl -n billing get deploy billing -o json 2>/dev/null | ckx_jq -e '
  .spec.template.spec as $s
  | ([($s.volumes // [])[] | select(.secret.secretName=="billing-db" and .secret.defaultMode==256) | .name]) as $v
  | ($v|length>0)
  and ([$s.containers[] | (.volumeMounts // [])[] | select(.mountPath=="/etc/billing" and .readOnly==true and (.name as $n | $v|index($n)))] | length>0)
  and ([$s.containers[] | (.env // [])[] | select(.valueFrom.secretKeyRef.name=="billing-db")] | length==0)
  and ([$s.containers[] | (.envFrom // [])[] | select(.secretRef.name=="billing-db")] | length==0)' >/dev/null \
  || fail "billing must mount Secret billing-db at /etc/billing (readOnly, defaultMode 0400) and read it through no env variable"
exit 0
