#!/bin/bash
. "$(dirname "$0")/_lib.sh"
as=system:serviceaccount:logs7:debugger
# Subresources need --subresource: "pods/log" would mean the Pod named "log".
for x in "get pods" "list pods" "get pods --subresource=log"; do [[ $(kubectl auth can-i $x -n logs7 --as=$as 2>/dev/null) == yes ]] || fail "debugger cannot $x"; done
