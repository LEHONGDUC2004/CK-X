#!/bin/bash
. "$(dirname "$0")/_lib.sh"
l=$(helm ls -a -n helm-apps -o json 2>/dev/null | jq -c "[.[] | select(.status != \"uninstalled\")]") || fail "Cannot list Helm releases in namespace helm-apps"
jq -e '.[] | select(.name=="legacy-api")' <<<"$l" >/dev/null && fail "Release legacy-api (stuck in $(jq -r '.[]|select(.name=="legacy-api")|.status' <<<"$l")) still exists"
exit 0
