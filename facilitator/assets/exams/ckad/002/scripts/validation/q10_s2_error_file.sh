#!/bin/bash
. "$(dirname "$0")/_lib.sh"
grep -q 'ERROR: /etc/oven/temperature not found' /opt/course/10/error.txt 2>/dev/null || fail "/opt/course/10/error.txt does not contain the error line the Pod logged"
