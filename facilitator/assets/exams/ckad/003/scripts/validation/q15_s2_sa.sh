#!/bin/bash
. "$(dirname "$0")/_lib.sh"
sa=$(kubectl get deploy vault-client -n vault-demo -o jsonpath='{.spec.template.spec.serviceAccountName}' 2>/dev/null) || fail "Deployment vault-client not found in namespace vault-demo"
[[ $sa == vault-client ]] || fail "Deployment vault-client uses ServiceAccount '${sa:-default}'"
