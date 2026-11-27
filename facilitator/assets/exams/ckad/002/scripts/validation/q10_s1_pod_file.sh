#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ -f /opt/course/10/pod.txt ]] || fail "/opt/course/10/pod.txt not found"
v=$(tr -d '[:space:]' < /opt/course/10/pod.txt)
[[ $v == oven || $v == pod/oven ]] || fail "/opt/course/10/pod.txt contains '$v' (not the failing Pod)"
