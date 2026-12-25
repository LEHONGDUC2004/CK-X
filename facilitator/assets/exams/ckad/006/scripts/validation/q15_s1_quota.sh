#!/bin/bash
. "$(dirname "$0")/_lib.sh"
q=$(kubectl get resourcequota objects -n sandbox -o json 2>/dev/null) || fail "ResourceQuota objects not found in namespace sandbox"
jq -e '.spec.hard | (.pods // .["count/pods"])=="2" and ((.["count/configmaps"] // .configmaps)=="3") and .["services.nodeports"]=="0"' <<<"$q" >/dev/null || fail "ResourceQuota objects has hard $(jq -c .spec.hard <<<"$q")"
