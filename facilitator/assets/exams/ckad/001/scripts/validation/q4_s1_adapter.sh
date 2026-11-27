#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod legacy -n adapter -o json 2>/dev/null) || fail "Pod legacy not found in namespace adapter"
n=$(jq '.spec as $s | [$s.volumes[]? | select(.emptyDir != null) | .name] as $ed
  | def m($c): [($s.containers[]?, $s.initContainers[]?) | select(.name==$c) | .volumeMounts[]? | select((.mountPath|rtrimstr("/"))=="/var/log/legacy") | .name];
  m("formatter") as $f | [m("app")[] as $v | select(any($f[]; .==$v) and any($ed[]; .==$v))] | length' <<<"$p")
img=$(jq -r '[(.spec.containers[]?, .spec.initContainers[]?) | select(.name=="formatter") | .image][0] // empty' <<<"$p")
[[ $img == busybox:1.36 ]] || fail "Pod legacy has no container formatter with image busybox:1.36"
[[ $n -ge 1 ]] || fail "app and formatter do not share an emptyDir volume at /var/log/legacy"
