#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'f=/opt/cka/c3-snapshot.db; [ -s $f ] || { echo missing; exit; }; [ $(stat -c %Y $f) -ge $(cat /var/lib/ckx/q15.start) ] || { echo old; exit; }; etcdutl snapshot status $f >/dev/null 2>&1 && echo ok || echo invalid')
[[ $r == ok ]] || fail "/opt/cka/c3-snapshot.db is $r"
