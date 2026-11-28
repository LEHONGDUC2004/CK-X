#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy slowapi -n slowapi -o json 2>/dev/null) || fail "Deployment slowapi not found in namespace slowapi"
l=$(jq -c '.spec.template.spec.containers[] | select(.name=="api") | .livenessProbe // empty' <<<"$d")
[[ -n $l ]] || fail "container api has no liveness probe"
jq -e '.httpGet.path=="/cgi-bin/health" and (.httpGet.port|tostring)=="8080"' <<<"$l" >/dev/null || fail "liveness probe no longer checks /cgi-bin/health on 8080: $l"
jq -e '(.timeoutSeconds // 1) >= 3' <<<"$l" >/dev/null || fail "liveness timeoutSeconds is $(jq -r '.timeoutSeconds // 1' <<<"$l"), the health endpoint needs about 2s"
