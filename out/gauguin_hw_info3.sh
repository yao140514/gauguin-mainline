#!/bin/bash
SSH="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
echo "=== iomem tail ==="
$SSH 'cat /proc/iomem' 2>/dev/null | tail -n +80
echo "=== los24 dts locate ==="
find /home/yao14/gauguin/los24/arch/arm64/boot/dts -maxdepth 3 -iname '*lagoon*' -o -maxdepth 3 -iname '*gauguin*' 2>/dev/null | head -20
echo "=== mainline gauguin dts reserved-memory ==="
D=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
ls -la $D 2>/dev/null
grep -n "reserved-memory\|reg = <0x" $D 2>/dev/null | head -60
echo "=== mainline sm6350 dtsi top nodes ==="
grep -nE "^	[a-z0-9_]+: [a-z0-9,-]+@[0-9a-f]+ \{" /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm6350.dtsi | head -60
echo HW_INFO3_DONE
