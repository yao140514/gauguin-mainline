#!/bin/sh
# 查看 modem 固件文件与相关 dmesg 细节
echo "=== firmware dir ==="
ls -la /lib/firmware/qcom/ 2>/dev/null | grep -iE 'modem|mba|ipa|adsp' | head -20
echo "=== all qcom fw count ==="
ls /lib/firmware/qcom/ | wc -l
echo "=== dmesg q6v5/ipa/modem detail ==="
dmesg | grep -iE 'modem|q6v5|rmnet|sipa' | head -30
echo "=== dpm/dpmap ==="
ls /sys/bus/msm_shared 2>/dev/null
ls /sys/class/ 2>/dev/null | grep -iE 'ipa|rmnet|wwan'
echo "=== rmnet link detail ==="
ip -d link show rmnet_ipa0 2>&1 | head -10
