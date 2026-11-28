#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/10/main-process.txt
[[ -s $f ]] || fail "$f does not exist"
grep -q 'nginx: master process' "$f" || fail "$f holds '$(head -c 80 "$f")' (expected the command line of the main process of container app)"
