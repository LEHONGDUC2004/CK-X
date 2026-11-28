#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy gateway -n gateway -o json 2>/dev/null) || fail "Deployment gateway not found in namespace gateway"
jq -e '[.spec.template.spec.volumes[]? | select(.configMap.name=="gateway-conf") | .name] as $v
       | any(.spec.template.spec.containers[] | select(.name=="nginx") | .volumeMounts[]?;
             .mountPath=="/etc/nginx/conf.d/default.conf" and .subPath=="default.conf" and (.name as $n | $v | index($n)))' <<<"$d" >/dev/null \
    || fail "container nginx does not mount key default.conf of ConfigMap gateway-conf at /etc/nginx/conf.d/default.conf with subPath"
rollout_ok gateway gateway || fail "Deployment gateway is not fully rolled out"
for p in $(live_pods gateway gateway); do
    ip=$(kubectl get pod "$p" -n gateway -o jsonpath='{.status.podIP}')
    r=$(probe curl -s -m 5 "http://$ip/") || fail "check pod could not run"
    [[ $r == "gateway v2" ]] || fail "Pod $p answers '$r' (expected 'gateway v2')"
done
