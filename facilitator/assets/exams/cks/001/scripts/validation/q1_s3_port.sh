#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ip=$(kubectl -n team-a get pod -l role=api -o jsonpath='{.items[0].status.podIP}' 2>/dev/null); [[ -n $ip ]] || fail "no api pod"
a=$(reach frontend-ns role=frontend "$ip" 8080); [[ $a == 200 ]] || fail "allowed source cannot reach 8080 ($a)"
p=$(reach frontend-ns role=frontend "$ip" 9090); [[ $p == 000 ]] || fail "allowed source reached port 9090 ($p): only TCP 8080 may be open"
exit 0
