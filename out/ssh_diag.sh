#!/bin/bash
echo "=== arp ==="
arp -a 2>/dev/null | head -10 || ip neigh | head -10
echo "=== ssh -v 连接卡点（8s） ==="
timeout 8 ssh -vv -o ConnectTimeout=5 -o BatchMode=yes root@192.168.0.56 'echo ALIVE' 2>&1 | head -25
echo "=== 端口 22 ==="
timeout 4 bash -c 'echo > /dev/tcp/192.168.0.56/22' 2>&1 && echo PORT22_OPEN || echo PORT22_FAIL
echo SSH_DIAG_DONE
