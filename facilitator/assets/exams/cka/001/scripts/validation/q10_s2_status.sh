#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster2-control-plane 'f=/opt/cka/etcd-status.txt; [ -s $f ] || { echo missing; exit; }; rev=$(etcdutl snapshot status /opt/cka/etcd-backup.db -w json 2>/dev/null | jq -r .revision); grep -q "REVISION" $f && grep -q "+-" $f && grep -qw "$rev" $f && echo ok || echo wrong')
[[ $r == ok ]] || fail "/opt/cka/etcd-status.txt on cluster2-control-plane is $r (expected the table status of the snapshot)"
