#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy checkout-green -n checkout -o json 2>/dev/null) || fail "Deployment checkout-green not found in namespace checkout"
r=$(jq -c '.spec.template.spec.containers[0].readinessProbe // empty' <<<"$d")
[[ -n $r ]] || fail "checkout-green has no readiness probe any more"
jq -e '.spec.template.spec.containers[0] | . as $c | .readinessProbe.httpGet.port as $p | ($p|tostring)=="80" or any($c.ports[]?; .name==$p and .containerPort==80)' <<<"$d" >/dev/null || fail "readiness probe of checkout-green checks port $(jq -r '.httpGet.port // "?"' <<<"$r") (nginx listens on 80)"
