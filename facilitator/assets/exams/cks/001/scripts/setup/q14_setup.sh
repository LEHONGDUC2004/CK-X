#!/bin/bash
# Q14: systemd socket unit (Accept=yes) listening on TCP 2323 on cluster3-worker, plus a decoy socket on 2324.
wait_api(){ for i in $(seq 1 100); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api
node-exec cluster3-worker <<'EOF' || exit 1
systemctl stop legacy-echo.socket legacy-stats.socket >/dev/null 2>&1
systemctl disable legacy-echo.socket legacy-stats.socket >/dev/null 2>&1
rm -f /etc/systemd/system/legacy-echo.socket /etc/systemd/system/legacy-echo@.service /etc/systemd/system/legacy-stats.socket /etc/systemd/system/legacy-stats@.service
cat > /etc/systemd/system/legacy-echo.socket <<'U'
[Unit]
Description=Legacy echo socket

[Socket]
ListenStream=2323
Accept=yes

[Install]
WantedBy=sockets.target
U
cat > /etc/systemd/system/legacy-echo@.service <<'U'
[Unit]
Description=Legacy echo service instance

[Service]
ExecStart=-/bin/cat
StandardInput=socket
U
cat > /etc/systemd/system/legacy-stats.socket <<'U'
[Unit]
Description=Legacy stats socket

[Socket]
ListenStream=2324
Accept=yes

[Install]
WantedBy=sockets.target
U
cat > /etc/systemd/system/legacy-stats@.service <<'U'
[Unit]
Description=Legacy stats service instance

[Service]
ExecStart=-/bin/cat
StandardInput=socket
U
systemctl daemon-reload
systemctl enable --now legacy-echo.socket legacy-stats.socket >/dev/null 2>&1
sleep 1
awk '$4=="0A" && $2 ~ /:0913$/' /proc/net/tcp /proc/net/tcp6 | grep -q . || exit 1
EOF
exit 0
