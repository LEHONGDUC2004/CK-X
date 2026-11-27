#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/6/rendered.yaml
[[ -s $f ]] || fail "$f not found"
r=$(kubectl create --dry-run=client -f "$f" -o json 2>/dev/null | jq -r '(.items // [.])[] | select(.kind=="Deployment") | "\(.metadata.name)|\(.spec.replicas)"')
[[ $r == 'webapp|3' ]] || fail "$f does not hold the chart rendered with replicaCount=3 (Deployment name|replicas = ${r:-none})"
