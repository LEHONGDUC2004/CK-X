#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(helm list -a -n web-apps -o json 2>/dev/null | jq -r '.[] | select(.name=="old-cache") | .status')
[[ -z $s || $s == uninstalled ]] || fail "release old-cache is still $s"
