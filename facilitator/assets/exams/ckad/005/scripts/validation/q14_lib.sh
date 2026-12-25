# dirmount: the Deployment mounts a volume of Secret smtp at /etc/smtp without subPath
dirmount() {
    kubectl get deploy notifier -n notify -o json 2>/dev/null | jq -e '[.spec.template.spec.volumes[]? | select(.secret.secretName=="smtp" or any(.projected.sources[]?; .secret.name=="smtp")) | .name] as $v
      | any(.spec.template.spec.containers[].volumeMounts[]?; (.mountPath|rtrimstr("/"))=="/etc/smtp" and (.subPath // "")=="" and (.name as $n | $v | index($n)))' >/dev/null
}
