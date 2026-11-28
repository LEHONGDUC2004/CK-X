#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get secret deploy-bot-token -n ci8 -o json 2>/dev/null) || fail "Secret deploy-bot-token not found in namespace ci8"
jq -e '.type=="kubernetes.io/service-account-token" and .metadata.annotations["kubernetes.io/service-account.name"]=="deploy-bot" and (.data.token // "")!=""' <<<"$s" >/dev/null || fail "deploy-bot-token is not a populated service account token Secret for deploy-bot"
