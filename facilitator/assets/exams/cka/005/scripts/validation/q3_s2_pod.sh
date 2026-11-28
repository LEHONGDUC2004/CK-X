#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod pinned -n topo3 -o json 2>/dev/null) || fail "Pod pinned not found in namespace topo3"
jq -e '(.spec.nodeSelector // {} | length)==0 and .spec.affinity==null and .spec.nodeName!=null' <<<"$p" >/dev/null || fail "Pod pinned sets its own placement rules or is not scheduled"
jq -e 'any(.spec.volumes[]?; .persistentVolumeClaim.claimName=="pinned")' <<<"$p" >/dev/null || fail "Pod pinned does not use PVC pinned"
[[ $(kubectl get pvc pinned -n topo3 -o jsonpath='{.spec.storageClassName} {.status.phase}') == "worker1-only Bound" ]] || fail "PVC pinned is not a Bound claim of worker1-only"
pod_ready pinned topo3 || fail "Pod pinned is not running"
[[ $(jq -r .spec.nodeName <<<"$p") == cluster1-worker ]] || fail "Pod pinned runs on $(jq -r .spec.nodeName <<<"$p")"
