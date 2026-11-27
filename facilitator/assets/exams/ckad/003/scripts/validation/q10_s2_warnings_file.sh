#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/10/warnings.txt
[[ -s $f ]] || fail "$f not found"
grep -q 'BackOff' "$f" || fail "$f does not hold the Warning events of namespace jobs-api"
grep -q 'Normal' "$f" && fail "$f also contains Normal events"
exit 0
