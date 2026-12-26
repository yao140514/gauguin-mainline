#!/bin/bash
HOST=192.168.0.45
echo "=== wsl ssh dir ==="
ls -la /home/yao14/.ssh/ 2>&1 | head -8
PUB=$(cat /home/yao14/.ssh/id_*.pub 2>/dev/null | head -1)
if [ -z "$PUB" ]; then
  echo "no pubkey, generating..."
  mkdir -p /home/yao14/.ssh && chmod 700 /home/yao14/.ssh
  ssh-keygen -t ed25519 -N '' -f /home/yao14/.ssh/id_ed25519 -q
  PUB=$(cat /home/yao14/.ssh/id_ed25519.pub)
fi
echo "pub len: ${#PUB}"
GAUGUIN_HOST=$HOST timeout 30 python3 /home/yao14/gauguin/tmp/empty_ssh.py "mkdir -p /root/.ssh && printf '%s\n' '$PUB' > /root/.ssh/authorized_keys && chmod 700 /root/.ssh && chmod 600 /root/.ssh/authorized_keys && wc -c /root/.ssh/authorized_keys" 2>&1 | tail -3
echo "=== test key ssh ==="
ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@$HOST 'echo KEYSSH_OK; uptime' 2>&1 | tail -3
