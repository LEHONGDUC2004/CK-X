#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/7/deploy.yaml
[[ -s $f ]] || fail "$f missing"
yq -e '.kind=="Deployment" and .metadata.name=="webapp" and .metadata.namespace=="kubesec" and (.spec.template.spec.containers[0].image=="nginx:1.27-alpine")' "$f" >/dev/null 2>&1 \
  || fail "deploy.yaml is no longer Deployment webapp (namespace kubesec, image nginx:1.27-alpine)"
r=$(kubesec scan "$f" 2>/dev/null) # exits 2 for a score of 0 too: read the report instead
ckx_jq -e '.[0].valid' <<<"$r" >/dev/null 2>&1 || fail "kubesec cannot read $f"
n=$(jq '.[0].scoring.critical // [] | length' <<<"$r")
[[ $n == 0 ]] || fail "kubesec still reports critical: $(jq -r '[.[0].scoring.critical[].id]|join(",")' <<<"$r")"
exit 0
