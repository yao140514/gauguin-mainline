#!/bin/bash
# 查看 modem-start 脚本内容、vendor 分区与 uim 服务启动顺序
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== /usr/local/bin/modem-start ==="
cat /usr/local/bin/modem-start 2>&1
echo "=== vendor 相关分区 ==="
ls -la /dev/disk/by-partlabel/ | grep -iE "vendor|system|persist|firmware"
echo "=== 分区信息 vendor ==="
lsblk -o NAME,SIZE,FSTYPE,LABEL 2>/dev/null | head -30
echo START_DONE
' 2>&1
echo "SCRIPT_RC=$?"
