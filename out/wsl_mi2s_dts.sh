#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom
echo "=== gauguin dts files ==="; ls $D | grep -i gauguin
echo "=== mi2s in gauguin dts ==="
grep -n 'mi2s' $D/sm7225-xiaomi-gauguin.dts | head -30
echo "=== mi2s in sm6350.dtsi ==="
grep -n 'mi2s' $D/sm6350.dtsi | head -20
echo "=== lpass_tlmm in gauguin dts ==="
grep -n 'lpass_tlmm\|lpi_tlmm\|lpass-lpi' $D/sm7225-xiaomi-gauguin.dts | head -20
echo "=== done ==="
