#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get secret gateway-env -n gateway -o json 2>/dev/null) || fail "Secret gateway-env not found in namespace gateway"
jq -e '(.data|keys)==["API_TOKEN","APP_ENV"] and (.data.APP_ENV|@base64d)=="production" and (.data.API_TOKEN|@base64d)=="tok-8812"' <<<"$s" >/dev/null \
    || fail "Secret gateway-env has keys $(jq -c '.data|keys' <<<"$s") (expected APP_ENV and API_TOKEN from the env file)"
