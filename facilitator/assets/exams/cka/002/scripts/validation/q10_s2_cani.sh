#!/bin/bash
. "$(dirname "$0")/_lib.sh"
as=system:serviceaccount:monitoring2:prom
for x in "get pods" "list pods" "watch pods" "list nodes" "get nodes"; do set -- $x; [[ $(kubectl auth can-i $1 $2 -A --as=$as 2>/dev/null) == yes ]] || fail "prom cannot $1 $2"; done
for x in "delete pods" "list secrets" "watch nodes" "create deployments"; do set -- $x; [[ $(kubectl auth can-i $1 $2 -A --as=$as 2>/dev/null) == no ]] || fail "prom may also $1 $2"; done
