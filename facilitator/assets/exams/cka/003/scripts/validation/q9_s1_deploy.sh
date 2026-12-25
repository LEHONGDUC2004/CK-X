#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy my-scheduler -n kube-system -o json 2>/dev/null) || fail "Deployment my-scheduler not found in namespace kube-system"
jq -e '.spec.template.spec.serviceAccountName=="my-scheduler" and .spec.template.spec.containers[0].image=="registry.k8s.io/kube-scheduler:v1.37.0"' <<<"$d" >/dev/null || fail "my-scheduler does not use ServiceAccount my-scheduler and image registry.k8s.io/kube-scheduler:v1.37.0"
jq -e '.spec.template.spec as $s | [$s.volumes[]? | select(.configMap.name=="my-scheduler-config" or any(.projected.sources[]?; .configMap.name=="my-scheduler-config")) | .name] as $v
  | $s.containers[0] | any(.volumeMounts[]?; .name as $n | $v | index($n)) and ([(.command // [])[], (.args // [])[]] | any(startswith("--config")))' <<<"$d" >/dev/null \
    || fail "my-scheduler does not mount ConfigMap my-scheduler-config and pass it with --config"
kubectl get configmap my-scheduler-config -n kube-system -o json 2>/dev/null | ckx_jq -e '.data | to_entries | any(.value | test("schedulerName: my-scheduler"))' >/dev/null || fail "ConfigMap my-scheduler-config does not hold the configuration"
rollout_ok my-scheduler kube-system || fail "Deployment my-scheduler is not running"
