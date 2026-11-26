#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
s=audit-secret-$RANDOM
kubectl -n default create secret generic $s --from-literal=token=TopSecretValue123 >/dev/null 2>&1 || fail "cannot create secret"
kubectl -n default create configmap $s --from-literal=k=ConfigValue456 >/dev/null 2>&1
kubectl -n default delete secret,configmap $s >/dev/null 2>&1
sleep 3
out=$(node-exec cluster2-control-plane "f=/var/log/kubernetes/audit-logs.txt
  l=\$(grep '\"name\":\"$s\"' \$f)
  [ -n \"\$l\" ] || { echo 'secret/configmap requests not logged'; exit 1; }
  echo \"\$l\" | grep -v '\"level\":\"Metadata\"' | grep -q . && { echo 'logged above Metadata level'; exit 1; }
  grep -qE 'VG9wU2VjcmV0VmFsdWUxMjM|TopSecretValue123|ConfigValue456' \$f && { echo 'content leaked into audit log'; exit 1; }
  echo ok")
[ "$out" = "ok" ] && ok "Metadata only" || fail "$out"
