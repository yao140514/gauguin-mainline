#!/bin/bash
# 检查 /lib/firmware/qcom 完整内容与 modem 相关分区
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== /lib/firmware/qcom 非 modem.b* 文件 ==="
ls /lib/firmware/qcom/ | grep -v "^modem\.b" | head -60
echo "=== 子目录 ==="
find /lib/firmware/qcom -maxdepth 2 -type d 2>/dev/null | head -20
echo "=== modem/dsp/firmware 分区 ==="
ls -la /dev/disk/by-partlabel/ | grep -iE "modem|dsp|firmware|imagefv|msadp"
echo "=== /root 下有无提取的源 ==="
ls -la /root/ | head -40
echo PART_CHECK_DONE
' 2>&1
echo "SCRIPT_RC=$?"
