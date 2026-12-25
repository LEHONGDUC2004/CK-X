#!/bin/bash
. "$(dirname "$0")/_lib.sh"
out=/opt/course/6/critical.txt
[[ -s $out ]] || fail "critical.txt missing"
exp=$(trivy image --skip-db-update --severity CRITICAL --scanners vuln -f json -q nginx:1.19 2>/dev/null | jq -r '.Results[]?.Vulnerabilities[]?.VulnerabilityID' | sort -u)
[[ -n $exp ]] || fail "checker could not compute CVEs from the image"
got=$(sed 's/\r//; s/^ *//; s/ *$//' "$out" | grep -v '^$' | sort -u)
[[ "$got" == "$exp" ]] || fail "critical.txt differs from the CRITICAL CVEs of nginx:1.19"
exit 0
