#!/bin/bash
. "$(dirname "$0")/_lib.sh"
as=system:serviceaccount:cicd:ci-bot
can() { kubectl auth can-i "$@" --as=$as 2>/dev/null; }
for v in get list watch patch; do [[ $(can $v deployments.apps -n cicd) == yes ]] || fail "ci-bot cannot $v deployments in cicd"; done
for v in create delete update deletecollection; do [[ $(can $v deployments.apps -n cicd) == no ]] || fail "ci-bot can $v deployments in cicd (too much)"; done
exit 0
