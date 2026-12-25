#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/9/alpine.spdx
[ -s "$f" ] || fail "missing $f"
grep -q '^SPDXVersion: SPDX-2' "$f" || fail "not an SPDX tag-value document"
grep -q '^PackageName:' "$f" || fail "document lists no packages"
ok "SPDX tag-value document"
