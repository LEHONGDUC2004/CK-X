#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
[ "$(kubectl -n apps get deploy cache-warmer -o jsonpath='{.spec.replicas}' 2>/dev/null)" = "0" ] || fail "culprit not handled yet"
out=$(node-exec cluster2-worker '
  systemctl is-active --quiet falco-modern-bpf || { echo "falco-modern-bpf is not running"; exit 1; }
  journalctl -u falco-modern-bpf --no-pager 2>/dev/null | grep "/etc/shadow" | grep "k8s_pod_name=cache-warmer-" | grep -q "k8s_ns_name=apps" || { echo "no enriched Falco event for cache-warmer reading /etc/shadow"; exit 1; }
  echo ok')
[ "$out" = "ok" ] && ok "Falco runs and recorded the culprit" || fail "$out"
