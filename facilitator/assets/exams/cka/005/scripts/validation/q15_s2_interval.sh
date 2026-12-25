#!/bin/bash
. "$(dirname "$0")/_lib.sh"
md5sum --status -c /opt/course/15/.chart.md5 || fail "the chart in /opt/course/15/exporter was changed"
v=$(helm get values exporter -n metrics15 -a -o json 2>/dev/null) || fail "release exporter not found in namespace metrics15"
jq -e '.config=={"interval":"15s","level":"debug"} and .replicaCount==3' <<<"$v" >/dev/null || fail "values of release exporter: $(jq -c . <<<"$v")"
rollout_ok exporter metrics15 || fail "Deployment exporter is not fully rolled out"
for p in $(live_pods exporter metrics15); do
    [[ $(kubectl exec $p -n metrics15 -- printenv INTERVAL 2>/dev/null) == 15s ]] || fail "Pod $p does not run with INTERVAL=15s"
done
