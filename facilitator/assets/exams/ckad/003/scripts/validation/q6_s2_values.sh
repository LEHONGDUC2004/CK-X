#!/bin/bash
. "$(dirname "$0")/_lib.sh"
st=$(helm ls -n web -o json 2>/dev/null | jq -r '.[] | select(.name=="webapp") | "\(.revision)|\(.status)"')
[[ ${st#*|} == deployed && ${st%|*} -ge 2 ]] || fail "Release webapp revision|status = ${st:-missing} (expected an upgraded, deployed release)"
v=$(helm get values webapp -n web --all -o json | jq -r '"\(.replicaCount)|\(.image.tag)"')
[[ $v == '2|1.26-alpine' ]] || fail "Release webapp replicaCount|image.tag = $v (expected: 2|1.26-alpine)"
