#!/bin/bash
# Q17: on cluster2-worker user "deploy" has NOPASSWD: ALL, user "olduser" is active (password, bash shell)
node-exec cluster2-worker <<'EOF' || exit 1
export DEBIAN_FRONTEND=noninteractive
if ! dpkg -s sudo >/dev/null 2>&1; then
  rm -f /usr/local/bin/sudo   # the CK-X shim (kind-setup): this task needs the real sudo
  for i in 1 2 3; do apt-get update -qq </dev/null >/dev/null 2>&1 && apt-get install -y -qq sudo </dev/null >/dev/null 2>&1 && break; sleep 5; done
fi
id deploy >/dev/null 2>&1 || useradd -m -s /bin/bash deploy
id olduser >/dev/null 2>&1 || useradd -m -s /bin/bash olduser
usermod -s /bin/bash olduser
usermod -U olduser 2>/dev/null
echo 'olduser:Old-Pass-2026!' | chpasswd
usermod -U olduser 2>/dev/null
rm -f /etc/sudoers.d/*
mkdir -p /etc/sudoers.d
echo 'deploy ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/deploy
chmod 440 /etc/sudoers.d/deploy
visudo -c >/dev/null
EOF
exit 0
