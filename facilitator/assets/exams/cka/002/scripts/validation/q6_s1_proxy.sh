#!/bin/bash
. "$(dirname "$0")/_lib.sh"
m=$(kubectl -n kube-system get configmap kube-proxy -o jsonpath='{.data.config\.conf}' | awk '/^mode:/{print $2}' | tr -d '"')
[[ -z $m || $m == iptables || $m == ipvs || $m == nftables ]] || fail "kube-proxy mode is '$m'"
for _ in $(seq 1 20); do
    s=$(kubectl -n kube-system get ds kube-proxy -o jsonpath='{.status.desiredNumberScheduled} {.status.numberReady} {.status.updatedNumberScheduled}')
    set -- $s; [[ $# == 3 && $1 == $2 && $1 == $3 ]] && exit 0; sleep 3
done
fail "kube-proxy is not ready on every node ($s)"
