#!/bin/bash
. "$(dirname "$0")/_lib.sh"
k=/opt/course/6/merged.kubeconfig
[[ -s $k ]] || fail "$k does not exist"
m=$(kubectl --kubeconfig $k config view --raw -o json 2>/dev/null) || fail "$k is not a valid kubeconfig"
srv=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
jq -e --arg s "$srv" 'any(.clusters[]; .cluster.server==$s and .cluster["certificate-authority-data"]!=null) and any(.clusters[]; .cluster.server=="https://staging.example.com:6443")' <<<"$m" >/dev/null || fail "$k does not hold both clusters (with embedded CA data)"
jq -e 'any(.users[]; .user.token=="stg-0p5-t0k3n") and any(.users[]; .user["client-certificate-data"]!=null)' <<<"$m" >/dev/null || fail "$k does not hold both users with embedded credentials"
[[ $(grep -c 'stg-0p5-t0k3n' /opt/course/6/staging.kubeconfig) == 1 && $(grep -c '^- name: staging' /opt/course/6/staging.kubeconfig) == 2 ]] || fail "/opt/course/6/staging.kubeconfig was changed"
