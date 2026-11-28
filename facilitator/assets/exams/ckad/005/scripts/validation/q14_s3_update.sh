#!/bin/bash
. "$(dirname "$0")/_lib.sh"
. "$(dirname "$0")/q14_lib.sh"
kubectl get deploy notifier -n notify >/dev/null 2>&1 || fail "Deployment notifier not found in namespace notify"
dirmount || fail "Secret smtp is not mounted as a whole directory at /etc/smtp, so updates cannot reach the Pod"
rollout_ok notifier notify || fail "Deployment notifier is not fully rolled out"
p=$(live_pods notifier notify | head -1)
uid=$(kubectl get pod "$p" -n notify -o jsonpath='{.metadata.uid}')
v="probe-$RANDOM$RANDOM"
kubectl -n notify patch secret smtp -p "{\"stringData\":{\"ckx-probe\":\"$v\"}}" >/dev/null || fail "could not update Secret smtp"
ok=0
for _ in $(seq 1 40); do
    [[ $(kubectl exec "$p" -n notify -- cat /etc/smtp/ckx-probe 2>/dev/null) == "$v" ]] && { ok=1; break; }
    sleep 4
done
kubectl -n notify patch secret smtp --type=json -p '[{"op":"remove","path":"/data/ckx-probe"}]' >/dev/null 2>&1
[[ $ok == 1 ]] || fail "a new key of Secret smtp did not appear in /etc/smtp of the running Pod $p"
[[ $(kubectl get pod "$p" -n notify -o jsonpath='{.metadata.uid}') == "$uid" ]] || fail "Pod $p was replaced"
