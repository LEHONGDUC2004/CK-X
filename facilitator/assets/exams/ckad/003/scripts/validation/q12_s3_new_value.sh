#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get cm app-settings -n settings -o jsonpath='{.data.PAGE_SIZE}' 2>/dev/null) == 50 ]] || fail "ConfigMap app-settings does not have PAGE_SIZE=50"
kubectl get deploy portal-ui -n settings >/dev/null 2>&1 || fail "Deployment portal-ui not found in namespace settings"
rollout_ok portal-ui settings || fail "Deployment portal-ui rollout is not complete"
kubectl exec "$(live_pods portal-ui settings | head -1)" -n settings -- printenv 2>/dev/null | grep -Eq '^([A-Z_]*)PAGE_SIZE=50$' || fail "The running portal-ui Pod does not see PAGE_SIZE=50 yet"
