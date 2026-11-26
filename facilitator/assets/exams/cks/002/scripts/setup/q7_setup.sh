#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl create namespace security --dry-run=client -o yaml | kubectl apply -f -
kubectl -n security create secret generic db-credentials --from-literal=username=db-admin-7f3 --from-literal=password='q9#Lm2!vXt8' --dry-run=client -o yaml | kubectl apply -f -
rm -f /home/candidate/user.txt /home/candidate/pass.txt
exit 0
