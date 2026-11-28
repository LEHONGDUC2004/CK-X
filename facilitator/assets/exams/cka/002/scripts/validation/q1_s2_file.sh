#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/1/revision.txt
[[ -s $f ]] || fail "$f does not exist"
[[ $(tr -d ' \n\r' < $f) == 2 ]] || fail "$f holds '$(head -c 20 $f)'"
