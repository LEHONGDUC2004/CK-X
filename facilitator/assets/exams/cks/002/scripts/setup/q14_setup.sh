#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
kubectl create namespace confidential --dry-run=client -o yaml | kubectl apply -f -
for s in db-password api-token payment-key; do
  retry kubectl -n confidential create secret generic $s --from-literal=value="$s-$(date +%s)"
done
node-exec cluster2-control-plane 'mkdir -p /etc/kubernetes/enc'
exit 0
