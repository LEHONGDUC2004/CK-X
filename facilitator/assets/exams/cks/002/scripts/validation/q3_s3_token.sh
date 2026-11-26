#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
      kubectl -n monitoring rollout status deploy/stats-monitor --timeout=60s >/dev/null 2>&1 || fail "rollout not complete"
      p=$(kubectl -n monitoring get pods -l app=stats-monitor -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp == null)][0].spec.volumes[].name' | tr '
' ' ')
      echo "$p" | grep -qw token || fail "pod has no projected token volume"
      echo "$p" | grep -q 'kube-api-access-' && fail "token is still automounted (kube-api-access volume)"
      t=$(kubectl -n monitoring exec deploy/stats-monitor -- cat /var/run/secrets/kubernetes.io/serviceaccount/token 2>/dev/null | cut -c1-3)
      [ "$t" = "eyJ" ] && ok "token injected" || fail "token not found in pod"
