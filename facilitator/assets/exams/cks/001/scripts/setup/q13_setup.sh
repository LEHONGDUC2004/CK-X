#!/bin/bash
# Q13: insecure control plane flags on cluster3 (profiling on, etcd client cert auth off); kube-bench installed on the control plane.
CP=cluster3-control-plane
wait_api(){ for i in $(seq 1 100); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
node-exec $CP <<'EOF' || exit 1
arch=$(dpkg --print-architecture)
if ! command -v kube-bench >/dev/null 2>&1; then
  mkdir -p /tmp/kb /etc/kube-bench
  curl -fsSL "https://github.com/aquasecurity/kube-bench/releases/download/v0.16.0/kube-bench_0.16.0_linux_${arch}.tar.gz" -o /tmp/kb/kb.tgz \
    && tar -xzf /tmp/kb/kb.tgz -C /tmp/kb && cp /tmp/kb/kube-bench /usr/local/bin/ && cp -r /tmp/kb/cfg /etc/kube-bench/
fi
command -v kube-bench >/dev/null
EOF
out=$(node-exec $CP <<'EOF'
ch=0
for c in kube-apiserver kube-controller-manager kube-scheduler; do
  p=/etc/kubernetes/manifests/$c.yaml
  grep -q -- '- --profiling=true' $p && continue
  sed -i '/--profiling=/d' $p
  sed -i '0,/^    - --/s//    - --profiling=true\n    - --/' $p
  ch=1
done
p=/etc/kubernetes/manifests/etcd.yaml
grep -q -- '--client-cert-auth=false' $p || { sed -i 's/--client-cert-auth=true/--client-cert-auth=false/' $p; ch=1; }
echo CHANGED=$ch
EOF
)
if [[ $out == *CHANGED=1* ]]; then sleep 40; fi
wait_api || exit 1
exit 0
