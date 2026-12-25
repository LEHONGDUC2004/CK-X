#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ip=$(kubectl -n team-a get pod -l role=api -o jsonpath='{.items[0].status.podIP}' 2>/dev/null); [[ -n $ip ]] || fail "no api pod"
a=$(reach frontend-ns role=frontend "$ip" 8080); [[ $a == 200 ]] || fail "role=frontend from team=frontend namespace cannot reach api:8080 ($a)"
d=$(reach team-a role=other "$ip" 8080); [[ $d == 000 ]] || fail "Pod in team-a itself reached api ($d): ingress is not denied by default"
exit 0
