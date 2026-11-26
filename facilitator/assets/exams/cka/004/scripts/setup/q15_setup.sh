#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl create namespace etcd-restore-marker --dry-run=client -o yaml | kubectl apply -f -
kubectl -n etcd-restore-marker create configmap marker --from-literal=snapshot=previous --dry-run=client -o yaml | kubectl apply -f -
sleep 3
node-exec cluster2-control-plane <<'EOF'
mkdir -p /opt/cka/backup
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /opt/cka/backup/etcd-snapshot-previous.db >/dev/null
touch -d '2 days ago' /opt/cka/backup/etcd-snapshot-previous.db
EOF
kubectl delete namespace etcd-restore-marker --wait=true --timeout=60s
exit 0
