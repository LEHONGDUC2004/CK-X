#!/bin/bash
. "$(dirname "$0")/_lib.sh"
grep -Eqi "node affinity/selector|didn't match|node\(s\) didn't" /opt/course/10/reason.txt 2>/dev/null || fail "/opt/course/10/reason.txt does not hold the scheduling failure message"
