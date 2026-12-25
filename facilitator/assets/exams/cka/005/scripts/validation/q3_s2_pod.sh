#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod pinned -n topo3 -o json 2>/dev/null) || fail "Pod pinned not found in namespace topo3"
jq -e '(.spec.nodeSelector // {} | length)==0 and .spec.affinity==null and .spec.nodeName!=null' <<<"$p" >/dev/null || fail "Pod pinned sets its own placement rules or is not scheduled"
jq -e 'any(.spec.volumes[]?; .persistentVolumeClaim.claimName=="pinned")' <<<"$p" >/dev/null || fail "Pod pinned does not use PVC pinned"
jq -e '.spec.containers[0] | (.image | test("^(docker[.]io/library/)?busybox:1[.]36$")) and ((.command // []) + (.args // []) | length==3 and (.[0] | test("^(/bin/)?sh$")) and .[1]=="-c" and (.[2] | test("^ *exec +sleep +86400 *$")))' <<<"$p" >/dev/null \
    || fail "Pod pinned does not run busybox:1.36 with sh -c 'exec sleep 86400'"
jq -e '(.spec.volumes[] | select(.persistentVolumeClaim.claimName=="pinned") | .name) as $v | any(.spec.containers[0].volumeMounts[]?; .name==$v and (.mountPath | rtrimstr("/"))=="/data")' <<<"$p" >/dev/null || fail "PVC pinned is not mounted at /data"
[[ $(kubectl get pvc pinned -n topo3 -o jsonpath='{.spec.storageClassName} {.status.phase}') == "worker1-only Bound" ]] || fail "PVC pinned is not a Bound claim of worker1-only"
pod_ready pinned topo3 || fail "Pod pinned is not running"
[[ $(jq -r .spec.nodeName <<<"$p") == cluster1-worker ]] || fail "Pod pinned runs on $(jq -r .spec.nodeName <<<"$p")"
