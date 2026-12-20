#!/bin/bash
# 音量键现状检查（设备侧 + DTS）
echo "=== 设备输入设备与按键 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== /proc/bus/input/devices ==="
cat /proc/bus/input/devices | grep -E "^N: Name|^H: Handlers|^B: KEY" | head -50
echo "=== dmesg 按键相关 ==="
dmesg | grep -iE "key|pon|volume|resin" | head -20
echo "=== 设备树中 keys 节点 ==="
find /sys/firmware/devicetree/base -maxdepth 5 -iname "*key*" 2>/dev/null | head
echo VOLUME_DEV_DONE
' 2>&1
echo "=== WSL 内核 DTS 中 keys 相关 ==="
grep -n -iE "keys|volume|pwrkey|resin" /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts | head -20
grep -n -iE "gpio-keys|pwrkey|resin|volume" /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm6350.dtsi | head -20
echo "SCRIPT_RC=$?"
