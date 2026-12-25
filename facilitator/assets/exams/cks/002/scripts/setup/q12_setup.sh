#!/bin/bash
# Q12: audit policy with only the lease rule on cluster2-control-plane; no audit flags/mounts/log in kube-apiserver
NODE=cluster2-control-plane
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }

# api_edit '<yq expression>': edit the kube-apiserver static Pod manifest on $NODE; sets CHANGED=1 when it was rewritten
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

node-exec $NODE <<'EOF'
mkdir -p /etc/kubernetes/logpolicy /var/log/kubernetes
rm -f /var/log/kubernetes/audit-logs.txt*
cat > /etc/kubernetes/logpolicy/audit-policy.yaml <<'YAML'
apiVersion: audit.k8s.io/v1
kind: Policy
# Do not generate events for the RequestReceived stage
omitStages:
- "RequestReceived"
rules:
# Do not log requests of the kubelet and system components to node leases
- level: None
  resources:
  - group: "coordination.k8s.io"
    resources: ["leases"]
# TODO: add your rules below
YAML
EOF

wait_api
api_edit '.spec.containers[0].command |= map(select(test("^--audit-") | not)) | del(.spec.containers[0].volumeMounts[] | select(.mountPath == "/etc/kubernetes/logpolicy" or .mountPath == "/var/log/kubernetes")) | del(.spec.volumes[] | select(.hostPath.path == "/etc/kubernetes/logpolicy" or .hostPath.path == "/var/log/kubernetes"))'
if [ "$CHANGED" = 1 ]; then sleep 20; wait_api; fi
exit 0
