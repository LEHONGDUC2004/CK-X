#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/9/exit-code.txt
[[ -s $f ]] || fail "$f does not exist"
[[ $(tr -d ' \n\r' < "$f") == 3 ]] || fail "$f holds '$(head -c 20 "$f")' (expected the exit code of the crashed container)"
