#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}' 2>/dev/null) || fail "ConfigMap coredns not found"
grep -qE '^\s*kubernetes\s+cluster\.local(\s|$)' <<<"$c" || fail "the kubernetes plugin of CoreDNS does not serve cluster.local: $(grep kubernetes <<<"$c" | head -1)"
