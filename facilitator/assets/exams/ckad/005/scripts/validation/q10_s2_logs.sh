#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/10/worker.log
[[ -s $f ]] || fail "$f does not exist"
grep -q 'processed batch' "$f" || fail "$f does not hold the logs of a worker container"
grep -q 'sidecar up' "$f" && fail "$f holds the logs of container sidecar"
[[ $(tr -d ' \n\r' < /opt/course/10/top.txt 2>/dev/null) == data-a/cruncher ]] || fail "worker.log must come from the Pod named in top.txt"
exit 0
