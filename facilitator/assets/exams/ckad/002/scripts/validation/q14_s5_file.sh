#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ -f /opt/course/14/can-i.txt ]] || fail "/opt/course/14/can-i.txt not found"
[[ $(tr -d '[:space:]' < /opt/course/14/can-i.txt) == yes ]] || fail "/opt/course/14/can-i.txt does not contain 'yes'"
