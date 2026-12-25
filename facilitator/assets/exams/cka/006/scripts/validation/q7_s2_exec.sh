#!/bin/bash
. "$(dirname "$0")/_lib.sh"
as=system:serviceaccount:logs7:debugger
[[ $(kubectl auth can-i create pods --subresource=exec -n logs7 --as=$as 2>/dev/null) == yes ]] || fail "debugger cannot exec into Pods"
for x in "delete pods -n logs7" "create pods -n logs7" "get secrets -n logs7" "create pods --subresource=exec -n default" "patch pods -n logs7" "get configmaps -n logs7" "watch pods -n logs7"; do
    [[ $(kubectl auth can-i $x --as=$as 2>/dev/null) == no ]] || fail "debugger may also: $x"
done
