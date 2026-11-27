#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ -f /opt/course/11/pod.txt ]] || fail "/opt/course/11/pod.txt not found"
v=$(tr -d '[:space:]' < /opt/course/11/pod.txt); v=${v#pod/}
live_pods hog crunchers | grep -qx "$v" || fail "/opt/course/11/pod.txt contains '$v', not the Pod that uses the most CPU"
