#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56"
$SSH 'bash -s' <<'EOF'
export DEBIAN_FRONTEND=noninteractive
if command -v rsync >/dev/null 2>&1; then
  echo "RSYNC_PRESENT $(rsync --version | head -1)"
else
  apt-get install -y --no-install-recommends rsync 2>&1 | tail -15
  command -v rsync && rsync --version | head -1
fi
echo "=== dmesg watchdog count last 10s ==="
dmesg | tail -5
file /dev/watchdog 2>&1
EOF
