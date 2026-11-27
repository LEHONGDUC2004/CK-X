#!/bin/bash
. "$(dirname "$0")/_lib.sh"
a=$(docker image inspect report-gen:2.1 --format '{{.Id}}' 2>/dev/null) || fail "Image report-gen:2.1 not found"
b=$(docker image inspect report-gen:latest --format '{{.Id}}' 2>/dev/null) || fail "Image report-gen:latest not found"
[[ $a == "$b" ]] || fail "report-gen:latest is not the same image as report-gen:2.1"
