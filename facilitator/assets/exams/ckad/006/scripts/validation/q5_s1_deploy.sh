#!/bin/bash
. "$(dirname "$0")/_lib.sh"
(cd /opt/course/5/base 2>/dev/null && sha256sum -c --quiet /var/lib/ckx/q5-base.sha >/dev/null 2>&1) || fail "the base in /opt/course/5/base was changed"
kubectl kustomize /opt/course/5/overlays/prod 2>/dev/null | grep -q 'name: web-prod' || fail "no working overlay in /opt/course/5/overlays/prod"
d=$(kubectl get deploy web-prod -n web-prod -o json 2>/dev/null) || fail "Deployment web-prod not found in namespace web-prod"
c=$(jq -c '.spec.template.spec.containers[] | select(.name=="web")' <<<"$d")
jq -e 'any(.env[]?; .name=="DEBUG")|not' <<<"$c" >/dev/null || fail "container web still has env DEBUG"
jq -e 'any(.env[]?; .name=="TEAM" and .value=="shop")' <<<"$c" >/dev/null || fail "container web lost env TEAM (only DEBUG must go)"
rollout_ok web-prod web-prod || fail "Deployment web-prod is not fully rolled out"
