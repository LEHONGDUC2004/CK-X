#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=/opt/course/6/webapp
[[ -d $c ]] || fail "$c not found"
o=$(helm template ckxtest $c --set banner=ckx-value 2>/dev/null) || fail "helm template fails for $c"
grep -qE "name: *[\"']?ckxtest-banner[\"']?" <<<"$o" || fail "the chart does not render a ConfigMap <release>-banner"
grep -qE "banner: *[\"']?ckx-value[\"']?" <<<"$o" || fail "ConfigMap <release>-banner does not take key banner from the value banner"
