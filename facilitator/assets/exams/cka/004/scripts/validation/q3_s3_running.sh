#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
r=$(kubectl -n relative-fawn get deploy wordpress -o jsonpath='{.spec.replicas}/{.status.readyReplicas}' 2>/dev/null)
[ "$r" = "3/3" ] || fail "replicas/ready=$r"
other=$(kubectl -n relative-fawn get pods -l app=wordpress -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' | grep -vc '^cluster1-worker2$')
[ "$other" = "0" ] && ok "3 pods on cluster1-worker2" || fail "$other pod(s) on other nodes"
