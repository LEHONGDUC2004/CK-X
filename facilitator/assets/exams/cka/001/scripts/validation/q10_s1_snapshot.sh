#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster2-control-plane 'f=/opt/cka/etcd-backup.db; [ -s $f ] || { echo missing; exit; }; [ $(stat -c %Y $f) -ge $(cat /var/lib/ckx/q10.start) ] || { echo old; exit; }; etcdutl snapshot status $f -w json >/dev/null 2>&1 && echo ok || echo invalid')
[[ $r == ok ]] || fail "/opt/cka/etcd-backup.db on cluster2-control-plane is $r"
