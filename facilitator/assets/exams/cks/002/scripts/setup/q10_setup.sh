#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl create namespace scan --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata: {name: web-legacy, namespace: scan}
spec:
  containers: [{name: c, image: "nginx:1.19"}]
---
apiVersion: v1
kind: Pod
metadata: {name: httpd-old, namespace: scan}
spec:
  containers: [{name: c, image: "httpd:2.4.39"}]
---
apiVersion: v1
kind: Pod
metadata: {name: toolbox, namespace: scan}
spec:
  containers: [{name: c, image: "busybox:1.37", command: ["sleep", "infinity"]}]
---
apiVersion: v1
kind: Pod
metadata: {name: infra, namespace: scan}
spec:
  containers: [{name: c, image: "registry.k8s.io/pause:3.10"}]
EOF
exit 0
