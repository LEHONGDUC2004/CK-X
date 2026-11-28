# rule PATH: the backends of the rule that matches PathPrefix PATH, as "name:port:weight" sorted
rule() {
    kubectl get httproutes.gateway.networking.k8s.io app-route -n web8 -o json 2>/dev/null | jq -r --arg p "$1" '
      [.spec.rules[]? | select(any(.matches[]?; (.path.type // "PathPrefix")=="PathPrefix" and (.path.value // "/")==$p) or ($p=="/" and ((.matches // [])|length)==0))][0].backendRefs // []
      | map("\(.name):\(.port):\(.weight // 1)") | sort | join(" ")'
}
