#!/bin/bash
. "$(dirname "$0")/_lib.sh"
l=$(helm ls -a -n helm-apps -o json 2>/dev/null | jq -c "[.[] | select(.status != \"uninstalled\")]") || fail "Cannot list Helm releases in namespace helm-apps"
jq -e '.[] | select(.name=="internal-v1")' <<<"$l" >/dev/null && fail "Release internal-v1 still exists"
kubectl get deploy internal-v1 -n helm-apps >/dev/null 2>&1 && fail "Resources of release internal-v1 still exist"
exit 0
