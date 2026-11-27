#!/bin/bash
. "$(dirname "$0")/_lib.sh"
sha256sum -c --quiet /var/lib/ckx/q8-base.sha256 >/dev/null 2>&1 || fail "Files in /opt/course/8/base were changed (only the prod overlay may be edited)"
d=$(kubectl kustomize /opt/course/8/overlays/prod 2>/dev/null | kubectl create --dry-run=client -f - -o json 2>/dev/null \
    | jq -r '(.items // [.])[] | select(.kind=="Deployment") | "\(.spec.template.spec.containers[0].image)|\(.spec.replicas)|\(.metadata.labels.env)"')
[[ $d == 'nginx:1.26-alpine|3|prod' ]] || fail "The prod overlay renders image|replicas|env = ${d:-nothing} (expected: nginx:1.26-alpine|3|prod)"
