#!/bin/bash
# 探测设备 ssh 响应卡在哪一步（短超时）
timeout 15 ssh -vv -o ConnectTimeout=5 -o BatchMode=yes root@192.168.0.56 'echo SSH_ALIVE; uptime' 2>&1 | tail -15
echo "rc=$?"
