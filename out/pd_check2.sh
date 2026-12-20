#!/bin/bash
# 查看 modem-start.service 内容 + 设备上的 pd json 文件 + 分区
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== modem-start.service ==="
systemctl cat modem-start.service 2>&1 | head -40
echo "=== pd json 文件 ==="
find / -maxdepth 5 -iname "*.json" 2>/dev/null | grep -iE "qcom|pd|vendor" | head -20
find /lib/firmware -iname "*pd*" 2>/dev/null | head -20
echo "=== 分区表 ==="
ls -la /dev/disk/by-partlabel/ 2>/dev/null | head -40
echo "=== vendor 挂载点 ==="
ls -la /vendor 2>/dev/null | head; mount | grep -iE "vendor|firmware" | head
echo PD2_DONE
' 2>&1
echo "SCRIPT_RC=$?"
