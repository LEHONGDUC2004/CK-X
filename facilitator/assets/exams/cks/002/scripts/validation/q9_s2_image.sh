#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/9/alpine.spdx
[ -s "$f" ] || fail "missing $f"
grep -q 'libcrypto3' "$f" || fail "libcrypto3 not in the SBOM"
grep -qE '3\.3\.[0-9]+-r[0-9]+' "$f" && ok "SBOM of the image with libcrypto3 3.3.x" || fail "SBOM is not for the image with libcrypto3 3.3.x"
