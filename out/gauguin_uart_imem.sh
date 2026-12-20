#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom
echo "=== gauguin dts uart/serial/chosen ==="
grep -n 'uart\|serial\|stdout\|chosen\|console' $D/sm7225-xiaomi-gauguin.dts | head -25
echo "=== sm6350.dtsi imem area ==="
sed -n '2848,2880p' $D/sm6350.dtsi
echo "=== sm6350 uart nodes ==="
sed -n '945,965p' $D/sm6350.dtsi
sed -n '1075,1090p' $D/sm6350.dtsi
echo UART_IMEM_DONE
