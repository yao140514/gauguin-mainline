#!/bin/bash
DTS=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom
echo "=== FP4 主线 i2c 节点内容（615-640）==="
sed -n '615,640p' $DTS/sm7225-fairphone-fp4.dts
echo "=== gauguin.dts 中 i2c 启用情况 ==="
grep -n -E "i2c[0-9]+|qupv3_id" $DTS/sm7225-xiaomi-gauguin.dts | head -20
echo "=== 设备上 i2c 情况 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
ls /dev/i2c-* 2>/dev/null || echo "no /dev/i2c-*"
ls /sys/bus/i2c/devices/ 2>/dev/null | head -20
dmesg | grep -iE "geni|i2c|qup" | head -12
which i2cdetect 2>/dev/null || echo "no i2cdetect"
echo SENSOR_PROBE_DONE
' 2>&1
echo "SCRIPT_RC=$?"
