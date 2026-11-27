#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/13/token
[[ -s $f ]] || fail "$f not found"
srv=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
u=$(curl -sk -X POST -H "Authorization: Bearer $(tr -d '[:space:]' < $f)" -H 'Content-Type: application/json' \
    -d '{"apiVersion":"authentication.k8s.io/v1","kind":"SelfSubjectReview"}' "$srv/apis/authentication.k8s.io/v1/selfsubjectreviews" | jq -r '.status.userInfo.username // empty')
[[ $u == system:serviceaccount:ci:builder ]] || fail "$f is not a valid decoded token of ServiceAccount builder (API says: ${u:-rejected})"
