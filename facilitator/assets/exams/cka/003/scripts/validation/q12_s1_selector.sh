#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy analytics -n analytics12 -o json 2>/dev/null) || fail "Deployment analytics not found in namespace analytics12"
jq -e '.spec.template.spec | (.nodeSelector.tier=="analytics" and ((.nodeSelector|length)==1)) or (((.nodeSelector // {})|length)==0 and any(.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[]?.matchExpressions[]?; .key=="tier" and .values==["analytics"]))' <<<"$d" >/dev/null \
    || fail "analytics does not select the nodes labeled tier=analytics: $(jq -c .spec.template.spec.nodeSelector <<<"$d")"
