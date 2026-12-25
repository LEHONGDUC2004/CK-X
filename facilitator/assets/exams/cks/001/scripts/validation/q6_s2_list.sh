#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/6/sbom.cdx.json; out=/opt/course/6/critical.txt
[[ -s $f && -s $out ]] || fail "sbom.cdx.json or critical.txt missing"
# expected list: scan the candidate's SBOM with the same DB (no DB update)
exp=$(trivy sbom --skip-db-update --severity CRITICAL -f json -q "$f" 2>/dev/null | jq -r '.Results[]?.Vulnerabilities[]?.VulnerabilityID' | sort -u)
[[ -n $exp ]] || fail "checker could not compute CVEs from the SBOM"
got=$(sed 's/\r//; s/^ *//; s/ *$//' "$out" | grep -v '^$' | sort -u)
[[ "$got" == "$exp" ]] || fail "critical.txt differs from the CRITICAL CVEs of the SBOM (expected $(wc -l <<<"$exp") ids, got $(wc -l <<<"$got"))"
exit 0
