#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
kubectl apply -f - <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata: {name: system-anonymous-access}
roleRef: {apiGroup: rbac.authorization.k8s.io, kind: ClusterRole, name: cluster-admin}
subjects:
- {apiGroup: rbac.authorization.k8s.io, kind: User, name: "system:anonymous"}
EOF
node-exec cluster2-control-plane <<'EOF'
m=/etc/kubernetes/manifests/kube-apiserver.yaml
# note: AlwaysAllow would silently turn anonymous auth off, so use RBAC without Node
sed -i 's|    - --authorization-mode=Node,RBAC|    - --authorization-mode=RBAC|' $m
sed -i 's|    - --enable-admission-plugins=NodeRestriction|    - --enable-admission-plugins=LimitRanger|' $m
grep -q -- '--anonymous-auth' $m || sed -i 's|    - --allow-privileged=true|    - --allow-privileged=true\n    - --anonymous-auth=true|' $m
# wait until the restarted API server accepts anonymous requests
for i in $(seq 1 60); do
  c=$(curl -sk -o /dev/null -w '%{http_code}' https://127.0.0.1:6443/api/v1/namespaces)
  [ "$c" = "200" ] && break
  sleep 3
done
EOF
wait_api
exit 0
