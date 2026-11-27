#!/bin/bash
. "$(dirname "$0")/_lib.sh"
spec=$(kubectl get deploy logger -n logging -o json 2>/dev/null) || fail "Deployment logger not found in namespace logging"
ok=$(jq -r '
  def mnt($all; $c): [$all[] | select(.name==$c) | .volumeMounts[]? | select((.mountPath|rtrimstr("/"))=="/var/log/app") | .name];
  .spec.template.spec as $p
  | [$p.volumes[]? | select(.emptyDir != null) | .name] as $ed
  | [$p.containers[]?, $p.initContainers[]?] as $all
  | mnt($all; "log-shipper") as $side
  | [mnt($all; "app")[] as $v | select(any($side[]; . == $v) and any($ed[]; . == $v))] | length' <<<"$spec")
[[ $ok -ge 1 ]] || fail "app and log-shipper do not share an emptyDir volume mounted at /var/log/app"
