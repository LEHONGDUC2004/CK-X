#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl -n kubesec get deploy webapp -o json 2>/dev/null) || fail "Deployment webapp missing"
t=$(mktemp --suffix=.json 2>/dev/null || mktemp)
jq '{apiVersion,kind,metadata:{name:.metadata.name,namespace:.metadata.namespace},spec}' <<<"$j" > "$t"
r=$(kubesec scan "$t" 2>/dev/null); rm -f "$t"
ckx_jq -e '.[0].valid' <<<"$r" >/dev/null 2>&1 || fail "kubesec cannot read the live object"
n=$(jq '.[0].scoring.critical // [] | length' <<<"$r")
[[ $n == 0 ]] || fail "live Deployment still has critical findings: $(jq -r '[.[0].scoring.critical[].id]|join(",")' <<<"$r")"
rollout_ok webapp kubesec || fail "rollout of webapp is not complete"
exit 0
