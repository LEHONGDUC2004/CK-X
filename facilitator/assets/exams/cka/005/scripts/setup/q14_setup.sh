#!/bin/bash
# Q14: kube-dns selector, a NetworkPolicy that only allows kube-system, a memory limit CoreDNS cannot live with.
kubectl -n kube-system delete networkpolicy dns-lockdown --ignore-not-found >/dev/null 2>&1
kubectl -n kube-system patch svc kube-dns --type=json -p '[{"op":"replace","path":"/spec/selector","value":{"k8s-app":"kube-dns"}}]' >/dev/null
kubectl -n kube-system patch deploy coredns --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/resources","value":{"limits":{"memory":"170Mi"},"requests":{"cpu":"100m","memory":"70Mi"}}}]' >/dev/null
kubectl -n kube-system rollout status deploy/coredns --timeout=120s >/dev/null 2>&1
kubectl -n kube-system patch svc kube-dns --type=json -p '[{"op":"replace","path":"/spec/selector","value":{"k8s-app":"kube-dns-v2"}}]' >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: dns-lockdown, namespace: kube-system}
spec:
  podSelector: {matchLabels: {k8s-app: kube-dns}}
  policyTypes: [Ingress]
  ingress:
  - from: [{podSelector: {}}]
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
YAML
kubectl -n kube-system patch deploy coredns --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/resources","value":{"limits":{"memory":"6Mi"},"requests":{"cpu":"100m","memory":"6Mi"}}}]' >/dev/null
exit 0
