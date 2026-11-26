#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
f=/home/candidate/alpine.spdx
[ -s "$f" ] || fail "missing $f"
grep -qiE 'SPDXVersion: SPDX-2|"spdxVersion"' "$f" || fail "not an SPDX document"
grep -q 'libcrypto3' "$f" || fail "libcrypto3 not in SBOM"
grep -qE '3\.3\.[0-9]+-r[0-9]+' "$f" && ok "SBOM of the 3.3.x image" || fail "SBOM is not for the image with libcrypto3 3.3.x"
