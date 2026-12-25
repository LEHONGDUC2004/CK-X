#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'f=/opt/cka/apiserver-expiry.txt; [ -s $f ] || { echo missing; exit; }; [ "$(tr -s "[:space:]" " " < $f | sed "s/^ //; s/ $//")" = "$(cat /var/lib/ckx/q14.expiry)" ] && echo ok || echo "wrong: $(head -c 60 $f)"')
[[ $r == ok ]] || fail "/opt/cka/apiserver-expiry.txt is $r (expected $(node-exec cluster3-control-plane 'cat /var/lib/ckx/q14.expiry'))"
