#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl -n server get deploy -o json 2>/dev/null) || fail "cannot list Deployments"
[ "$(echo "$j" | jq '.items | length')" = "3" ] || fail "expected the 3 Deployments api, frontend, worker"
n=$(echo "$j" | jq '[.items[] | select(.spec.template.spec.runtimeClassName != "untrusted")] | length')
[ "$n" = "0" ] && ok "all Deployments use untrusted" || fail "$n Deployment(s) without runtimeClassName untrusted"
