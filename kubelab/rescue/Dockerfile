FROM cka-kadm:1.37
COPY --from=registry.k8s.io/etcd:3.6.8-0 /usr/local/bin/etcdctl /usr/local/bin/etcdutl /usr/local/bin/
COPY --from=traefik:v3.6.6 /usr/local/bin/traefik /usr/local/bin/
COPY --from=busybox:1.37 /bin/busybox /usr/local/bin/busybox
COPY gateway.yaml /opt/cka/gateway.yaml
RUN sed -i 's/172.29.244.1/172.30.248.1/' /opt/cka/start && ln -s /usr/local/bin/busybox /usr/local/bin/vi && etcdctl version && etcdutl version && traefik version && busybox echo OK
