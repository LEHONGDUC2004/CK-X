#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-worker 'b=$(systemctl show kubelet -p ExecStart | grep -o "path=[^ ;]*" | head -1 | cut -d= -f2); [ -x "$b" ] && echo ok || echo "$b"')
[[ $r == ok ]] || fail "the kubelet unit starts '$r', which does not exist"
