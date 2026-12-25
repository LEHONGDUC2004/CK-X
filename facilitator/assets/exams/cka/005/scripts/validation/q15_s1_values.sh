#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(helm status exporter -n metrics15 -o json 2>/dev/null) || fail "release exporter not found in namespace metrics15"
[[ $(jq -r .info.status <<<"$s") == deployed ]] || fail "release exporter is $(jq -r .info.status <<<"$s")"
v=$(helm get values exporter -n metrics15 -a -o json 2>/dev/null)
jq -e '.replicaCount==3 and .config.level=="debug" and .image.tag=="1.25-alpine" and .image.repository=="nginx"' <<<"$v" >/dev/null || fail "release exporter does not have the values from before the failed upgrade: $(jq -c . <<<"$v")"
rollout_ok exporter metrics15 || fail "Deployment exporter is not fully rolled out"
