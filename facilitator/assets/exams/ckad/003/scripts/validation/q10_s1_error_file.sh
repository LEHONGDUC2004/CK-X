#!/bin/bash
. "$(dirname "$0")/_lib.sh"
grep -q "FATAL: unknown MODE 'qeue'" /opt/course/10/error.txt 2>/dev/null || fail "/opt/course/10/error.txt does not hold the error line of the failing container"
