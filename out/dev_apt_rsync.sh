#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56"
$SSH 'bash -s' <<'EOF'
export DEBIAN_FRONTEND=noninteractive
echo "=== ubuntu.sources ==="
cat /etc/apt/sources.list.d/ubuntu.sources 2>/dev/null | head -20
echo "=== apt-get update ==="
apt-get -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 update 2>&1 | tail -15
echo "=== install rsync ==="
apt-get install -y --no-install-recommends rsync 2>&1 | tail -10
command -v rsync && rsync --version | head -1
EOF
