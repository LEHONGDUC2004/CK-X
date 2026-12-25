#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ip=$(kubectl -n team-a get pod -l role=api -o jsonpath='{.items[0].status.podIP}' 2>/dev/null); [[ -n $ip ]] || fail "no api pod"
b=$(reach other role=frontend "$ip" 8080); [[ $b == 000 ]] || fail "role=frontend Pod from namespace other reached api ($b)"
c=$(reach frontend-ns role=backend "$ip" 8080); [[ $c == 000 ]] || fail "role=backend Pod from namespace team=frontend reached api ($c)"
exit 0
