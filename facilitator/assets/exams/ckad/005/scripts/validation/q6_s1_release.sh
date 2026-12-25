#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(helm list -n colors -o json 2>/dev/null | jq -c '.[] | select(.name=="color")')
[[ -n $s ]] || fail "release color not found in namespace colors"
jq -e '.status=="deployed"' <<<"$s" >/dev/null || fail "release colors/color is $(jq -r .status <<<"$s") (expected deployed)"
a=$(jq -r .app_version <<<"$s"); [[ $a == 1.20.0 ]] || fail "release color has appVersion $a (expected 1.20.0)"
v=$(helm get values color -n colors -o json 2>/dev/null)
[[ $v == null || $v == '{}' ]] || fail "release color was installed with values on the command line ($v); put them into the chart's values.yaml"
