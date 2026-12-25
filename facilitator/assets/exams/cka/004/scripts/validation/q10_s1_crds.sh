#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
f=/home/candidate/resources.yaml
[ -s "$f" ] || fail "missing $f"
for c in certificaterequests.cert-manager.io certificates.cert-manager.io challenges.acme.cert-manager.io clusterissuers.cert-manager.io issuers.cert-manager.io orders.acme.cert-manager.io; do
  grep -q "$c" "$f" || fail "$c not listed"
done
grep -E '\.(gateway\.networking\.k8s\.io|argoproj\.io)' "$f" && fail "contains non cert-manager CRDs"
grep -qE 'cert-manager\.io +(.* )?[0-9]{4}-[0-9]{2}-[0-9]{2}T' "$f" && ok "default format, cert-manager only" || fail "not kubectl default output (NAME ... CREATED AT columns)"
