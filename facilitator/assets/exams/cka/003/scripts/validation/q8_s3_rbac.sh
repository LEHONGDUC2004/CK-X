#!/bin/bash
. "$(dirname "$0")/_lib.sh"
as=system:serviceaccount:ci8:deploy-bot
for v in get list update; do [[ $(kubectl auth can-i $v deployments -n ci8 --as=$as 2>/dev/null) == yes ]] || fail "deploy-bot cannot $v deployments in ci8"; done
for x in "delete deployments ci8" "create deployments ci8" "list secrets ci8" "list deployments default"; do set -- $x; [[ $(kubectl auth can-i $1 $2 -n $3 --as=$as 2>/dev/null) == no ]] || fail "deploy-bot may also $1 $2 in $3"; done
