#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== mounts/df ==="
df -h | head -20
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINT /dev/sda | head -45
echo "=== root ==="
ls -la /root | head -30
echo "=== /usr/share 下固件/传感器相关 ==="
ls -la /usr/share | grep -iE "qcom|sensor|hexagon" 
find /usr/share /etc /var -maxdepth 4 -iname "*sensor*" 2>/dev/null | head -20
echo "=== /lib/firmware/qcom 更多 ==="
ls /lib/firmware/qcom | tail -30
ls /lib/firmware/qcom/sm7225 2>/dev/null | head -20
echo "=== 有没有 hexagonrpcd/sensh 二进制 ==="
which hexagonrpcd hexagonrpcd-sdsp sensh 2>/dev/null || echo none
ls /usr/libexec 2>/dev/null | head -20
echo ROOTFS_INFO_DONE
' 2>&1
echo RC=$?
