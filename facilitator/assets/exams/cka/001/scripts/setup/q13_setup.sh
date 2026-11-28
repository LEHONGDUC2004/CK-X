#!/bin/bash
# Q13: the kubernetes plugin of CoreDNS serves cluster.loca instead of cluster.local.
cat > /tmp/ckx-Corefile <<'COREFILE'
.:53 {
    errors
    health {
       lameduck 5s
    }
    ready
    kubernetes cluster.loca in-addr.arpa ip6.arpa {
       pods insecure
       fallthrough in-addr.arpa ip6.arpa
       ttl 30
    }
    prometheus :9153
    forward . /etc/resolv.conf {
       max_concurrent 1000
    }
    cache 30 {
       disable success cluster.local
       disable denial cluster.local
    }
    loop
    reload
    loadbalance
}
COREFILE
kubectl -n kube-system create configmap coredns --from-file=Corefile=/tmp/ckx-Corefile --dry-run=client -o yaml | kubectl apply -f - >/dev/null 2>&1
kubectl -n kube-system rollout restart deployment coredns >/dev/null
kubectl -n kube-system rollout status deployment coredns --timeout=120s >/dev/null 2>&1
exit 0
