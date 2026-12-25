#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for f in deploy.yaml:apps/v1:Deployment hpa.yaml:autoscaling/v2:HorizontalPodAutoscaler; do
    IFS=: read -r file api kind <<<"$f"
    grep -qE '^[^#]*apiVersion"?:.*v[0-9]+(alpha|beta)' /opt/course/11/$file && fail "/opt/course/11/$file still uses a removed API version"
    s=$(kubectl apply --dry-run=server -n ledger -f /opt/course/11/$file -o jsonpath='{.apiVersion}|{.kind}' 2>/tmp/q11.err) || fail "/opt/course/11/$file is still invalid: $(head -c 150 /tmp/q11.err)"
    [[ $s == "$api|$kind" ]] || fail "/opt/course/11/$file uses $s (expected: $api|$kind)"
done
