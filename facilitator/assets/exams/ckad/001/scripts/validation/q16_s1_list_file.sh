#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/16/databases.txt
[[ -s $f ]] || fail "$f not found"
[[ $(grep -v '^\s*$' "$f") == $'dbs-a/orders-db\ndbs-b/tmp-db\ndbs-b/users-db' ]] || fail "$f does not list the three Databases as <namespace>/<name>, sorted"
