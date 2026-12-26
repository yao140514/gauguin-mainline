#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56"
$SSH 'bash -s' <<'EOF'
mkdir -p /root/fxdl && cd /root/fxdl || exit 1
export DEBIAN_FRONTEND=noninteractive
apt-get download firefox=162.0.1~build1 2>&1 | tail -4
ls -la /root/fxdl
echo "=== dpkg-deb info ==="
dpkg-deb -I /root/fxdl/firefox_*.deb 2>/dev/null | grep -E 'Package|Version|Architecture|Installed-Size' | head -5
EOF
