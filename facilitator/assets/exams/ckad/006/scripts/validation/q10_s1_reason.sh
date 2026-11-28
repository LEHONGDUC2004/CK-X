#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/10/reason.txt
[[ -s $f ]] || fail "$f does not exist"
[[ $(tr -d ' \n\r' < "$f") == OOMKilled ]] || fail "$f holds '$(head -c 40 "$f")' (expected the reason of the last termination)"
