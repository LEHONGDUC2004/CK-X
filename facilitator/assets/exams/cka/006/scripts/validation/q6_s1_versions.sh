#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get crd widgets.app.example.com -o json 2>/dev/null) || fail "CRD widgets.app.example.com not found"
jq -e 'any(.spec.versions[]; .name=="v1" and .served and (.storage|not)) and any(.spec.versions[]; .name=="v2" and .served and .storage and .schema.openAPIV3Schema.properties.spec.properties.color.type=="string")' <<<"$c" >/dev/null \
    || fail "versions are $(jq -c '[.spec.versions[] | {name,served,storage}]' <<<"$c")"
