#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/12/error.txt
[[ -s $f ]] || fail "$f does not exist"
grep -q 'ERROR: input file /data/in.cvs not found' $f || fail "$f does not hold the error of the failing container: $(head -c 100 $f)"
