#!/bin/bash
# Q11: default cluster Corefile; a separate CoreDNS for corp.internal.
cat > /tmp/ckx-Corefile <<'COREFILE'
.:53 {
    errors
    health {
       lameduck 5s
    }
    ready
    kubernetes cluster.local in-addr.arpa ip6.arpa {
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
kubectl -n kube-system rollout restart deployment coredns >/dev/null; kubectl -n kube-system rollout status deployment coredns --timeout=120s >/dev/null 2>&1
img=$(kubectl -n kube-system get deploy coredns -o jsonpath='{.spec.template.spec.containers[0].image}')
kubectl delete namespace corp-dns --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace corp-dns >/dev/null
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: ConfigMap
metadata: {name: corp-dns, namespace: corp-dns}
data:
  Corefile: |
    corp.internal:53 {
        hosts {
            10.1.2.3 api.corp.internal
        }
    }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: corp-dns, namespace: corp-dns}
spec:
  replicas: 1
  selector: {matchLabels: {app: corp-dns}}
  template:
    metadata: {labels: {app: corp-dns}}
    spec:
      containers:
      - name: coredns
        image: $img
        args: ["-conf", "/etc/coredns/Corefile"]
        volumeMounts: [{name: conf, mountPath: /etc/coredns}]
      volumes: [{name: conf, configMap: {name: corp-dns}}]
---
apiVersion: v1
kind: Service
metadata: {name: corp-dns, namespace: corp-dns}
spec:
  selector: {app: corp-dns}
  ports: [{name: dns, port: 53, protocol: UDP}, {name: dns-tcp, port: 53, protocol: TCP}]
YAML
kubectl -n corp-dns rollout status deploy/corp-dns --timeout=120s >/dev/null 2>&1
exit 0
