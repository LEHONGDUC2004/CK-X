#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
retry kubectl apply --server-side -f https://github.com/cert-manager/cert-manager/releases/download/v1.21.3/cert-manager.crds.yaml
rm -f /home/candidate/resources.yaml /home/candidate/subject.yaml
exit 0
