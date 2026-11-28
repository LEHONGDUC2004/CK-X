#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc payments -n legacy -o json 2>/dev/null) || fail "Service payments not found in namespace legacy"
jq -e '.spec.type=="ExternalName" and (.spec.externalName|rtrimstr("."))=="payments.ext.svc.cluster.local"' <<<"$s" >/dev/null || fail "Service payments is $(jq -r '"\(.spec.type) \(.spec.externalName)"' <<<"$s") (expected ExternalName payments.ext.svc.cluster.local)"
for _ in 1 2 3; do
    r=$(probe curl -s -m 5 http://payments.legacy/); rc=$?
    [[ $rc == 2 ]] && fail "check pod could not run"
    [[ $r == payments-ok ]] && exit 0; sleep 3
done
fail "http://payments.legacy returns '$r' (expected payments-ok)"
