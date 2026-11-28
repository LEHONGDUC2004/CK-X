#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl -n kube-system get svc kube-dns -o jsonpath='{.spec.selector}') == '{"k8s-app":"kube-dns"}' ]] || fail "Service kube-dns selects $(kubectl -n kube-system get svc kube-dns -o jsonpath='{.spec.selector}')"
