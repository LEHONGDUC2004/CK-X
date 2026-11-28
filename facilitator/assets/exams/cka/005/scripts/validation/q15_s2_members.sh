#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'f=/opt/cka/members.txt; [ -s $f ] || { echo missing; exit; }; grep -q "+-" $f && grep -q "cluster3-control-plane" $f && grep -qi "PEER ADDRS" $f && echo ok || echo wrong')
[[ $r == ok ]] || fail "/opt/cka/members.txt is $r (expected the member list as a table)"
