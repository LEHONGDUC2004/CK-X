#!/bin/bash
# Q14: three Secrets stored unencrypted in "confidential"; no encryption config on cluster2-control-plane
NODE=cluster2-control-plane
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }

api_edit() {
  local f=/tmp/ckx-api-$$.yaml
  CHANGED=0
  node-exec $NODE 'cat /etc/kubernetes/manifests/kube-apiserver.yaml' > "$f" || return 1
  cp "$f" "$f.orig"; yq -i '.' "$f.orig"
  yq -i "$1" "$f" || return 1
  if ! cmp -s "$f" "$f.orig"; then
    local b; b=$(base64 < "$f" | tr -d '\n')
    node-exec $NODE "echo $b | base64 -d > /root/ckx-api-new.yaml && cp /root/ckx-api-new.yaml /etc/kubernetes/manifests/kube-apiserver.yaml"
    CHANGED=1
  fi
  rm -f "$f" "$f.orig"
}

wait_api
# delete the namespace while a previous encryption config (if any) can still decode its Secrets
kubectl delete namespace confidential --ignore-not-found --wait=true --timeout=120s >/dev/null 2>&1
node-exec $NODE 'mkdir -p /etc/kubernetes/enc; rm -f /etc/kubernetes/enc/encryption.yaml'
api_edit '.spec.containers[0].command |= map(select(test("^--encryption-provider-config") | not)) | del(.spec.containers[0].volumeMounts[] | select(.mountPath == "/etc/kubernetes/enc")) | del(.spec.volumes[] | select(.hostPath.path == "/etc/kubernetes/enc"))'
if [ "$CHANGED" = 1 ]; then sleep 20; fi
wait_api
kubectl create namespace confidential >/dev/null 2>&1
for s in db-password api-token payment-key; do
  retry kubectl -n confidential create secret generic $s --from-literal=value="$s-$(date +%s)"
done
exit 0
