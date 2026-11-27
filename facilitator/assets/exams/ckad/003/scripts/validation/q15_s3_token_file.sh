#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy vault-client -n vault-demo >/dev/null 2>&1 || fail "Deployment vault-client not found in namespace vault-demo"
rollout_ok vault-client vault-demo || fail "Deployment vault-client rollout is not complete"
t=$(kubectl exec "$(live_pods vault-client vault-demo | head -1)" -n vault-demo -- cat /var/run/vault/token 2>/dev/null)
[[ -n $t ]] || fail "/var/run/vault/token not found in the running Pod"
pl=$(cut -d. -f2 <<<"$t" | tr '_-' '/+'); while (( ${#pl} % 4 )); do pl+='='; done
sub=$(base64 -d <<<"$pl" 2>/dev/null | jq -r .sub)
[[ $sub == system:serviceaccount:vault-demo:vault-client ]] || fail "The token in /var/run/vault/token belongs to '$sub'"
