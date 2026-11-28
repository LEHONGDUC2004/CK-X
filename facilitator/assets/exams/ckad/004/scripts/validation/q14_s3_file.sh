#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/14/quota.txt
[[ -s $f ]] || fail "$f does not exist"
grep -q 'compute' "$f" || fail "$f does not describe ResourceQuota compute"
grep -E 'requests\.cpu +450m' "$f" >/dev/null && grep -E 'limits\.memory +768Mi' "$f" >/dev/null || fail "$f does not show the usage of 3 running Pods (requests.cpu 450m, limits.memory 768Mi)"
