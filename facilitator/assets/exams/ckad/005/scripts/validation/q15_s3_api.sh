#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get sa restricted -n tokens -o jsonpath='{.automountServiceAccountToken}' 2>/dev/null) == false ]] || fail "ServiceAccount restricted still automounts its token by default"
d=$(kubectl get deploy api -n tokens -o json 2>/dev/null) || fail "Deployment api not found in namespace tokens"
jq -e '(.spec.template.spec.serviceAccountName // "default")=="restricted" and .spec.template.spec.automountServiceAccountToken==true' <<<"$d" >/dev/null || fail "api does not run as restricted with automountServiceAccountToken true on the Pod"
rollout_ok api tokens || fail "Deployment api is not fully rolled out"
p=$(live_pods api tokens | head -1)
kubectl exec "$p" -n tokens -- test -s /var/run/secrets/kubernetes.io/serviceaccount/token 2>/dev/null || fail "Pod $p of api has no token at the default path"
