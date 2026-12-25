#!/bin/bash
# Q17: cluster3-worker without the CRI kernel parameters, and a .deb with a service that is not installed yet.
node-exec cluster3-worker <<'NODE' || exit 1
rm -f /etc/sysctl.d/99-kubernetes-cri.conf
sysctl -qw net.ipv6.conf.all.forwarding=0 net.bridge.bridge-nf-call-ip6tables=0
systemctl disable --now cri-shim >/dev/null 2>&1; dpkg --purge cri-shim >/dev/null 2>&1
P=/tmp/cri-shim; rm -rf $P; mkdir -p $P/DEBIAN $P/usr/bin $P/usr/lib/systemd/system /opt/cka
printf 'Package: cri-shim\nVersion: 0.3.9\nArchitecture: all\nMaintainer: ops <ops@example.com>\nDescription: CRI shim for the container runtime\n' > $P/DEBIAN/control
printf '#!/bin/sh\nexec sleep infinity\n' > $P/usr/bin/cri-shim && chmod 755 $P/usr/bin/cri-shim
printf '[Unit]\nDescription=CRI shim\n\n[Service]\nExecStart=/usr/bin/cri-shim\nRestart=always\n\n[Install]\nWantedBy=multi-user.target\n' > $P/usr/lib/systemd/system/cri-shim.service
dpkg-deb --root-owner-group --build $P /opt/cka/cri-shim_0.3.9_all.deb >/dev/null && rm -rf $P && systemctl daemon-reload
NODE
exit 0
