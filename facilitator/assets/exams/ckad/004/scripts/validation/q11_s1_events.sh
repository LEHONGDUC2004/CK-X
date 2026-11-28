#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/11/warnings.txt
[[ -s $f ]] || fail "$f does not exist"
grep -q 'Warning' "$f" || fail "$f contains no Warning events"
grep -q 'worker-' "$f" || fail "$f has no event of the failing worker Pod"
grep -qw 'Normal' "$f" && fail "$f also contains Normal events (filter on type Warning)"
exit 0
