#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
j=$(kubectl -n drill-pod get pod log-pod -o json 2>/dev/null) || { echo "ERR: Pod log-pod not found"; exit 1; }
n=$(echo "$j" | jq -r "[.spec.containers[] | \"\(.name)=\(.image)\"] | sort | join(\",\")")
case "$n" in "app=busybox"*",tailer=busybox"*) ;; *) echo "ERR: containers are $n, expected app and tailer (busybox)"; exit 1;; esac
echo "OK"; exit 0
