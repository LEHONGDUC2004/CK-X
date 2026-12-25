#!/bin/bash
# Q6: image nginx:1.19 pulled locally; trivy vulnerability DB cached so candidate and checker use the same DB.
rm -rf /opt/course/6; mkdir -p /opt/course/6
for i in 1 2 3; do docker pull nginx:1.19 >/dev/null 2>&1 && break; sleep 5; done
for i in 1 2 3; do trivy image --download-db-only >/dev/null 2>&1 && break; sleep 5; done
n=$(trivy image --skip-db-update --severity CRITICAL --scanners vuln -f json nginx:1.19 2>/dev/null | jq '[.Results[]?.Vulnerabilities[]?] | length' 2>/dev/null)
[[ ${n:-0} -gt 0 ]] || { echo "trivy found no CRITICAL in nginx:1.19 (n=${n:-?}): image or database download failed" >&2; exit 1; }
exit 0
