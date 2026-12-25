#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy shop -n shop8 -o json 2>/dev/null) || fail "Deployment shop not found in namespace shop8"
r=$(jq -c '.spec.template.spec.containers[0].readinessProbe // empty' <<<"$d")
[[ -n $r ]] || fail "the readiness probe of shop was removed"
jq -e '.spec.template.spec.containers[0] as $c | $c.readinessProbe.httpGet as $h | $h != null
    and (($h.path // "/") | . == "/" or . == "/ready") and ($h.scheme // "HTTP") == "HTTP"
    and ($h.port == 80 or any($c.ports[]?; .name == $h.port and .containerPort == 80))' <<<"$d" >/dev/null || fail "readiness probe $r is not an HTTP probe on a path that answers 200"
want='server { listen 80; location = / { return 200 "shop-ok\n"; } location = /ready { return 200 "ready\n"; } location / { return 404; } }'
kubectl get configmap shop-conf -n shop8 -o json 2>/dev/null | ckx_jq -e --arg w "$want" '(.data | keys) == ["default.conf"] and (.data["default.conf"] | rtrimstr("\n")) == $w' >/dev/null || fail "ConfigMap shop-conf was changed"
jq -e '.spec.template.spec as $s | any($s.volumes[]?; .configMap.name == "shop-conf" and (.name as $n | any($s.containers[0].volumeMounts[]?; .name == $n and (.mountPath | rtrimstr("/")) == "/etc/nginx/conf.d")))' <<<"$d" >/dev/null || fail "shop no longer mounts ConfigMap shop-conf"
