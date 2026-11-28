#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(helm status web -n web-apps -o json 2>/dev/null) || fail "release web not found in namespace web-apps"
jq -e '.info.status=="deployed"' <<<"$s" >/dev/null || fail "release web is $(jq -r .info.status <<<"$s") (expected deployed)"
jq -e '.version>=2' <<<"$s" >/dev/null || fail "release web is at revision $(jq -r .version <<<"$s") (expected an upgrade of the existing release)"
