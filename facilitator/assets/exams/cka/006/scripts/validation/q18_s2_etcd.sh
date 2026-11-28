#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=etcd-ca
r=$(node-exec cluster3-control-plane "w=\$(grep '^$c=' /var/lib/ckx/q18.want); g=\$(grep '^$c=' /opt/cka/ca-expiry.txt 2>/dev/null | tr -s ' ' | sed 's/ *\$//'); [ -n \"\$g\" ] && [ \"\$g\" = \"\$w\" ] && echo ok || echo \"'\$g' (expected '\$w')\"")
[[ $r == ok ]] || fail "$c in /opt/cka/ca-expiry.txt: $r"
