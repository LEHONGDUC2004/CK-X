#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/19/listener.txt
[ -s "$f" ] || fail "missing $f"
v=$(tr -d ' \t\r\n' < "$f")
[[ $v =~ ^batch-jobs/report-gen-[a-z0-9]+-[a-z0-9]{5}$ ]] && ok "$v" || fail "content '$v' is not the namespace/pod of the Pod listening on 6666"
