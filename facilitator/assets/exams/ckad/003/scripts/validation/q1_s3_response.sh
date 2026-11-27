#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(cat /opt/course/1/response.txt 2>/dev/null) == 'inventory api v1' ]] || fail "/opt/course/1/response.txt does not hold the response of http://localhost:8080"
