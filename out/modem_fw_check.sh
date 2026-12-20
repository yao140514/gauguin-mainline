#!/bin/bash
# 查看 gauguin DTS 的 modem/adsp/ipa 配置段 + 设备 rootfs 固件情况
echo "=== gauguin DTS 500-640 行 ==="
sed -n '500,640p' /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "=== 设备 rootfs 固件与 remoteproc ==="
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
ls -la /lib/firmware/qcom/ 2>/dev/null | head -60
echo "--- remoteproc ---"
ls /sys/class/remoteproc/ 2>/dev/null
for r in /sys/class/remoteproc/remoteproc*; do echo "$r: $(cat $r/name 2>/dev/null) state=$(cat $r/state 2>/dev/null)"; done
echo "--- dmesg remoteproc/mpss ---"
dmesg | grep -iE "remoteproc|q6v5|mpss|modem|ipa" | head -45
echo FW_DONE
' 2>&1
echo "SCRIPT_RC=$?"
