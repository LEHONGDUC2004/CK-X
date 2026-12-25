#!/bin/bash
# Q13: kube-apiserver with anonymous auth on, authorization RBAC,Node (wrong order), no NodeRestriction; anonymous bound to cluster-admin
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata: {name: system-anonymous-access}
roleRef: {apiGroup: rbac.authorization.k8s.io, kind: ClusterRole, name: cluster-admin}
subjects:
- {apiGroup: rbac.authorization.k8s.io, kind: User, name: "system:anonymous"}
YAML
node-exec cluster2-control-plane <<'EOF'
m=/etc/kubernetes/manifests/kube-apiserver.yaml
before=$(md5sum $m)
# Node must stay in the list (kubelets need it), only the order is wrong: the task asks for exactly Node,RBAC
# any indentation: the other setups rewrite this manifest with yq
sed -i -E 's|^( *- --authorization-mode=).*|\1RBAC,Node|; s|^( *- --enable-admission-plugins=).*|\1LimitRanger|; /^ *- --anonymous-auth=/d; s|^( *- )kube-apiserver$|\1kube-apiserver\n\1--anonymous-auth=true|' $m
[ "$before" = "$(md5sum $m)" ] || sleep 25
# wait until the (restarted) API server accepts anonymous requests
for i in $(seq 1 60); do
  c=$(curl -sk -o /dev/null -w '%{http_code}' https://127.0.0.1:6443/api/v1/namespaces)
  [ "$c" = "200" ] && break
  sleep 3
done
[ "$c" = "200" ] || { echo "anonymous requests still get HTTP $c" >&2; exit 1; }
EOF
[ $? = 0 ] || exit 1
wait_api
exit 0
