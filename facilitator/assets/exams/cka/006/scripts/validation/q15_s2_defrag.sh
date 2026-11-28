#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'n=$(crictl logs $(crictl ps -q --name etcd | head -1) 2>&1 | grep -c "finished defragmenting"); [ "$n" -gt "$(cat /var/lib/ckx/q15.defrag 2>/dev/null || echo 0)" ] && echo ok || echo no')
[[ $r == ok ]] || fail "etcd was not defragmented"
