#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get configmap app-files -n appcfg -o json 2>/dev/null) || fail "ConfigMap app-files not found in namespace appcfg"
jq -e '(.data|keys)==["app.properties","features.json","logging.properties"]' <<<"$c" >/dev/null || fail "ConfigMap app-files has keys $(jq -c '.data|keys' <<<"$c")"
for f in app.properties logging.properties features.json; do
    [[ $(jq -r --arg f $f '.data[$f]' <<<"$c") == "$(cat /opt/course/12/conf/$f)" ]] || fail "key $f does not hold the content of the file"
done
