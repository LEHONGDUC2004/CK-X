#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/10/top.txt
[[ -s $f ]] || fail "$f does not exist"
[[ $(tr -d ' \n\r' < "$f") == data-a/cruncher ]] || fail "$f holds '$(head -c 60 "$f")'"
