#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy catalog -n catalog-prod -o json 2>/dev/null) || fail "Deployment catalog not found in namespace catalog-prod"
jq -e 'any(.spec.template.spec.containers[]; .name=="catalog" and .image=="nginx:1.26-alpine")' <<<"$d" >/dev/null || fail "container catalog does not use nginx:1.26-alpine"
jq -e '.spec.replicas==3' <<<"$d" >/dev/null || fail "Deployment catalog has $(jq -r .spec.replicas <<<"$d") replicas (expected 3)"
kubectl get svc catalog -n catalog-prod >/dev/null 2>&1 || fail "Service catalog not found in namespace catalog-prod"
rollout_ok catalog catalog-prod || fail "Deployment catalog is not fully rolled out"
kubectl kustomize /opt/course/7/overlays/prod 2>/dev/null | grep -qE '^  name: db-creds(-[a-z0-9]+)?$' || fail "the overlay does not generate Secret db-creds"
s=$(kubectl get secrets -n catalog-prod -o json | jq -c '[.items[] | select(.metadata.name|test("^db-creds(-[a-z0-9]{6,})?$"))]')
jq -e 'length>=1' <<<"$s" >/dev/null || fail "no generated Secret db-creds in namespace catalog-prod"
jq -e 'any(.[]; (.data.DB_USER|@base64d)=="catalog" and (.data.DB_PASSWORD|@base64d)=="s3cr3t")' <<<"$s" >/dev/null || fail "Secret db-creds does not hold DB_USER=catalog and DB_PASSWORD=s3cr3t"
