#!/bin/bash
# rerender OLD NEW KIND FIELD: render a copy of the chart with every value OLD of values.yaml set to NEW.
# The field only follows if it really comes from values.yaml, whatever the key is called.
rerender() {
    local t; t=$(mktemp -d) || return 1
    cp -r /opt/course/6/webapp/. "$t" \
        && OLD=$1 NEW=$2 yq -i '(.. | select(tag != "!!map" and tag != "!!seq" and . == env(OLD))) = env(NEW)' "$t/values.yaml" \
        && helm template color "$t" -n colors 2>/dev/null | KIND=$3 yq -N "select(.kind == strenv(KIND)) | $4"
    rm -rf "$t"
}
