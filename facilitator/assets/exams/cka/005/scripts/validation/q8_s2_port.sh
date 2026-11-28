#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc shop -n shop8 -o json 2>/dev/null) || fail "Service shop not found in namespace shop8"
cp=$(kubectl get deploy shop -n shop8 -o json | jq -c '[.spec.template.spec.containers[0].ports[]?]')
jq -e --argjson cp "$cp" '.spec.type=="NodePort" and any(.spec.ports[]; .nodePort==30500 and (((.targetPort // .port)|tostring)=="80" or (.targetPort as $t | any($cp[]; .name==$t and .containerPort==80))))' <<<"$s" >/dev/null \
    || fail "Service shop does not send node port 30500 to container port 80"
