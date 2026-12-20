#!/bin/bash
SSH="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
{
echo "=== ssh uname ==="
$SSH 'uname -r; cat /proc/cmdline' 2>&1
echo "=== /proc/iomem ==="
$SSH 'cat /proc/iomem' 2>&1 | head -80
echo "=== reserved-memory nodes ==="
$SSH 'ls /sys/firmware/devicetree/base/reserved-memory 2>/dev/null | head -60' 2>&1
} > /tmp/gauguin_hw_info.txt 2>&1
echo "=== los24 lagoon dts files ==="
ls /home/yao14/gauguin/los24/arch/arm64/boot/dts/qcom/ 2>/dev/null | grep -iE 'lagoon|gauguin|sm6125' | head -30
echo "=== sm6350.dtsi key addresses ==="
grep -nE "gcc@|ufshc@|ufsphy@|sdhc@|usb@|mdss@|dispcc@|gpu@|tlmm@|qupv3@|spmi@|rpmhcc@|pdc@|intc@| timer@|watchdog@|tsens" /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm6350.dtsi 2>/dev/null | head -50
echo GAUGUIN_HW_INFO_DONE
