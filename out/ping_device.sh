#!/bin/bash
echo "=== ping ==="
ping -c 3 -W 2 192.168.0.56 2>&1 | tail -3
echo "=== ssh test ==="
timeout 12 ssh -o ConnectTimeout=6 -o BatchMode=yes -o StrictHostKeyChecking=no root@192.168.0.56 'echo SSH_ALIVE; uptime; pgrep -fa ninja | head -2' 2>&1 | head -6
echo "rc=$?"
echo PING_DONE
