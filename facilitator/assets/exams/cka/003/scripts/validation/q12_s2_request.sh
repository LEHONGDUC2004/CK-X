#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get deploy analytics -n analytics12 -o jsonpath='{.spec.template.spec.containers[0].resources.requests.cpu}' 2>/dev/null) || fail "Deployment analytics not found"
m=$(awk -v c="$c" 'BEGIN{ if (c ~ /m$/) { sub(/m$/,"",c); print c+0 } else if (c=="") print 0; else print c*1000 }')
[[ -n $c && $m -le 200 && $m -gt 0 ]] || fail "analytics requests cpu '$c' (expected at most 200m)"
