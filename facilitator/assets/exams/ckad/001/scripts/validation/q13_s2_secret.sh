#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get secret builder-token -n ci -o json 2>/dev/null) || fail "Secret builder-token not found in namespace ci"
jq -e '.type=="kubernetes.io/service-account-token" and .metadata.annotations["kubernetes.io/service-account.name"]=="builder" and (.data.token // "" | length > 0)' <<<"$s" >/dev/null || fail "Secret builder-token is not a populated service-account-token Secret for builder"
