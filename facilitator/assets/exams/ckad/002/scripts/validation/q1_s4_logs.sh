#!/bin/bash
. "$(dirname "$0")/_lib.sh"
grep -q 'sun-cipher id: 5b9c1065-e39d-4a43-a04a-e59bcea3e03f' /opt/course/1/logs 2>/dev/null || fail "/opt/course/1/logs does not contain the container's log line"
