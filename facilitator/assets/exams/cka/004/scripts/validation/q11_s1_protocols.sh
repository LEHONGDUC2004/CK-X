#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
c=$(kubectl -n nginx-static get cm nginx-config -o jsonpath='{.data.nginx\.conf}' 2>/dev/null)
l=$(echo "$c" | grep -E '^\s*ssl_protocols')
echo "$l" | grep -q 'TLSv1.2' && echo "$l" | grep -q 'TLSv1.3' && ok "$l" || fail "ssl_protocols line: $l"
