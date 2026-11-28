#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'f=/opt/cka/etcd-endpoint.txt; [ -s $f ] || { echo missing; exit; }; grep -q "+-" $f && grep -q "DB SIZE" $f && grep -q "2379" $f && echo ok || echo wrong')
[[ $r == ok ]] || fail "/opt/cka/etcd-endpoint.txt is $r (expected the endpoint status table)"
