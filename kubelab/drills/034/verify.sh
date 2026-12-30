#!/usr/bin/env bash
set -euo pipefail
[[ $(kubectl config current-context) == cka-drills ]] || { echo 'Cần context cka-drills'; exit 1; }
k(){ kubectl -n cka-drills "$@"; }
k get service/portal -o json | jq -e --argjson want '{"apiVersion":"v1","kind":"Service","metadata":{"name":"portal"},"spec":{"selector":{"app":"web"},"ports":[{"port":80,"targetPort":80}],"sessionAffinity":"ClientIP"}}' 'def fits($w):
 . as $got |
 if ($w|type)=="object" then (type=="object" and all($w|keys[]; . as $key | ($got|has($key)) and ($got[$key]|fits($w[$key]))))
 elif ($w|type)=="array" then (type=="array" and ($w|length)==length and
 (if all($w[];type=="string") then ($w|sort)==sort else all($w|keys[];. as $key|($got[$key]|fits($w[$key]))) end))
 else .==$w end;
fits($want) and (.metadata.deletionTimestamp==null)
 and .spec.selector==$want.spec.selector and .spec.type==($want.spec.type//"ClusterIP")' >/dev/null
echo PASS
