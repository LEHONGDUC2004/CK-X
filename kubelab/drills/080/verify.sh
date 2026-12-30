#!/usr/bin/env bash
set -euo pipefail
[[ $(kubectl config current-context) == cka-drills ]] || { echo 'Cần context cka-drills'; exit 1; }
k(){ kubectl -n cka-drills "$@"; }
k get pod/web -o json | jq -e --argjson want '{"apiVersion":"v1","kind":"Pod","metadata":{"name":"web"},"spec":{"containers":[{"name":"app","image":"nginx:alpine","volumeMounts":[{"name":"data","mountPath":"/info"}]}],"volumes":[{"name":"data","downwardAPI":{"items":[{"path":"name.txt","fieldRef":{"fieldPath":"metadata.name"}}]}}]}}' '(.spec.volumes |= map(select(.name=="data"))) | (.spec.containers[0].volumeMounts |= map(select(.name=="data"))) | def fits($w):
 . as $got |
 if ($w|type)=="object" then (type=="object" and all($w|keys[]; . as $key | ($got|has($key)) and ($got[$key]|fits($w[$key]))))
 elif ($w|type)=="array" then (type=="array" and ($w|length)==length and
 (if all($w[];type=="string") then ($w|sort)==sort else all($w|keys[];. as $key|($got[$key]|fits($w[$key]))) end))
 else .==$w end;
fits($want) and (.metadata.deletionTimestamp==null)
' >/dev/null
echo PASS
