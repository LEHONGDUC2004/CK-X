#!/bin/bash
. "$(dirname "$0")/_lib.sh"
. "$(dirname "$0")/q14_lib.sh"
kubectl get deploy notifier -n notify >/dev/null 2>&1 || fail "Deployment notifier not found in namespace notify"
dirmount || fail "Secret smtp is not mounted as a whole directory at /etc/smtp (without subPath)"
rollout_ok notifier notify || fail "Deployment notifier is not fully rolled out"
p=$(live_pods notifier notify | head -1)
[[ $(kubectl exec "$p" -n notify -- cat /etc/smtp/user 2>/dev/null) == mailer ]] || fail "/etc/smtp/user in Pod $p does not hold the Secret value"
