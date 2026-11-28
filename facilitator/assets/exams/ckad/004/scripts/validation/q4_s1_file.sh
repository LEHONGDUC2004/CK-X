#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/4/deploy.yaml
[[ -s $f ]] || fail "$f does not exist"
o=$(kubectl create --dry-run=client -o json -f "$f" 2>/dev/null) || fail "$f is not a valid manifest"
jq -e '[if .kind=="List" then .items[] else . end | select(.kind=="Deployment" and .metadata.name=="ledger-api" and .spec.replicas==3)] | length==1' <<<"$o" >/dev/null \
    || fail "$f does not contain a Deployment ledger-api with 3 replicas"
