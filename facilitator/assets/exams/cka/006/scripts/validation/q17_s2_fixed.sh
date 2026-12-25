#!/bin/bash
. "$(dirname "$0")/_lib.sh"
m=$(node-exec cluster3-control-plane 'cat /etc/kubernetes/manifests/warmup.yaml' | yq -o=json '.' 2>/dev/null)
[[ -n $m ]] || fail "warmup.yaml is missing or not valid YAML"
want=$(cat <<'EOF'
x=$(head -c 20000000 /dev/zero | tr '\0' a); echo warm; exec sleep 86400
EOF
)
jq -e --arg c "$want" '.spec.containers[0] | .command==["sh","-c",$c] and .args==null and .resources.limits.memory!=null' <<<"$m" >/dev/null || fail "warmup: the command was changed or the memory limit removed"
r=$(node-exec cluster3-control-plane 'sleep 5; p=$(crictl pods --name warmup --state ready -q | head -1); c=$(crictl ps --pod "$p" --state running -q | head -1); [ -n "$c" ] && crictl logs $c 2>&1 | grep -q warm && echo ok || echo "not running"')
[[ $r == ok ]] || fail "warmup: $r"
