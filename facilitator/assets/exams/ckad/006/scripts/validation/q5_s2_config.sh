#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy web-prod -n web-prod -o json 2>/dev/null) || fail "Deployment web-prod not found in namespace web-prod"
cm=$(jq -r '.spec.template.spec.containers[] | select(.name=="web") | .envFrom[]?.configMapRef.name // empty' <<<"$d" | head -1)
[[ $cm =~ ^web-config-prod-[a-z0-9]+$ ]] || fail "container web loads ConfigMap '$cm' (expected the generated web-config-prod-<hash>)"
kubectl get configmap "$cm" -n web-prod -o json 2>/dev/null | jq -e '.data=={"CACHE":"on","LOG_LEVEL":"warn","REGION":"eu"}' >/dev/null || fail "ConfigMap $cm does not hold exactly CACHE=on, LOG_LEVEL=warn, REGION=eu"
rollout_ok web-prod web-prod || fail "Deployment web-prod is not fully rolled out"
p=$(live_pods web-prod web-prod | head -1)
[[ $(kubectl exec "$p" -n web-prod -- printenv LOG_LEVEL 2>/dev/null) == warn ]] || fail "LOG_LEVEL in Pod $p is not warn"
