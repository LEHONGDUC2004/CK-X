#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/11/logs.txt
grep -q 'processing batch' "$f" 2>/dev/null || fail "$f does not hold the logs of that Pod"
grep -q 'waiting for work' "$f" && fail "$f contains logs of other Pods"
exit 0
