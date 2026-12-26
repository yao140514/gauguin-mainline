#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c
D=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "=== qcom.c 1040-1135 ==="
sed -n '1040,1135p' $F
echo "=== dts swr2 ports ==="
grep -n "ports-word-length\|ports-hstart\|ports-hstop\|swr2:\|soundwire-v1.5.1\|tx-port-mapping\|tx-channel-mapping" $D | head -20
echo "=== dts lines around swr2 ==="
L=$(grep -n "3230000.soundwire\|swr2:" $D | head -1 | cut -d: -f1)
echo "L=$L"
sed -n "${L},$((L+45))p" $D
echo "=== done ==="
