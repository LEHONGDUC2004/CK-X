#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ -f /opt/course/16/shortname.txt ]] || fail "/opt/course/16/shortname.txt not found"
[[ $(tr -d '[:space:]' < /opt/course/16/shortname.txt) == bkp ]] || fail "/opt/course/16/shortname.txt does not contain the CRD's short name"
