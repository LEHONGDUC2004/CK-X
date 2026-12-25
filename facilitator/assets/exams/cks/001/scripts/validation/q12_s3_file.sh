#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/12/kernel.txt; [[ -s $f ]] || fail "$f missing or empty"
inner=$(kubectl -n sandbox exec sandboxed -- uname -r 2>/dev/null | tr -d '\r\n')
host=$(node-exec cluster2-worker 'uname -r' | tr -d '\r\n')
got=$(tr -d '\r\n ' < "$f")
[[ -n $inner && $inner != "$host" && $got == "$inner" ]] || fail "kernel.txt='$got', sandbox kernel='$inner', host='$host'"
exit 0
