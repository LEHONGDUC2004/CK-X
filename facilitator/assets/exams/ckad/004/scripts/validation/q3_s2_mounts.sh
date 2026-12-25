#!/bin/bash
. "$(dirname "$0")/_lib.sh"
# mount of claim shared-pvc at PATH in the pod's first container; prints "readOnly-flag"
mnt() {
    kubectl get pod "$1" -n shared -o json 2>/dev/null | jq -r --arg p "$2" '
        [.spec.volumes[]? | select(.persistentVolumeClaim.claimName=="shared-pvc")] as $v
        | [.spec.containers[].volumeMounts[]? | select((.mountPath|rtrimstr("/"))==$p and (.name as $n | any($v[]; .name==$n)))] as $m
        | if ($m|length)==0 then "none" else (($m[0].readOnly // false) or any($v[]; .name==$m[0].name and (.persistentVolumeClaim.readOnly // false))) | tostring end'
}
w=$(mnt writer /data); [[ -n $w ]] || fail "Pod writer not found in namespace shared"
[[ $w != none ]] || fail "Pod writer does not mount claim shared-pvc at /data"
r=$(mnt reader /in); [[ -n $r ]] || fail "Pod reader not found in namespace shared"
[[ $r != none ]] || fail "Pod reader does not mount claim shared-pvc at /in"
[[ $r == true ]] || fail "Pod reader mounts the claim read-write (expected read-only)"
[[ $(kubectl get pod writer reader -n shared -o jsonpath='{.items[*].spec.containers[0].image}') == "busybox:1.36 busybox:1.36" ]] || fail "writer and reader must use image busybox:1.36"
pod_ready reader shared || fail "Pod reader is not Ready"
kubectl exec reader -n shared -- touch /in/.ckx-write-test >/dev/null 2>&1 && fail "Pod reader can write to /in"
exit 0
