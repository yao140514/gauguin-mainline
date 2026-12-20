#!/bin/bash
DTS=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom
echo "=== FP4 主线 dts 中 i2c/sensor 相关 ==="
grep -n -iE "i2c|sensor|accel|icm|bu270|ak099|mag" $DTS/sm7225-fairphone-fp4.dts | head -30
echo "=== 主线 sm6350.dtsi 中 i2c 控制器 ==="
grep -n "i2c@" $DTS/sm6350.dtsi | head -20
echo "=== 主线 sm6350.dtsi 中 lpi/i2c 相关 pinctrl ==="
grep -n "lpass_lpi\|lpi_i2c\|i2c_" $DTS/sm6350.dtsi | head -20
echo "=== 下游 lagoon-lpi.dtsi 中 i2c 相关 ==="
grep -n -iE "i2c|qup" /home/yao14/gauguin/tmp/lagoon-lpi.dtsi | head -30
echo "=== 下游 gauguin-sm6350.dtsi 中全部 qupv3 引用 ==="
python3 - <<'EOF'
import zipfile, re
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/arch/arm64/boot/dts/vendor/qcom/'
g = z.read(base + 'gauguin-sm6350.dtsi').decode('utf-8', errors='replace')
for i, l in enumerate(g.splitlines(), 1):
    if re.search(r'qupv3|&qup|i2c|spi', l, re.I):
        print(f"{i}: {l.strip()[:140]}")
EOF
echo SENSOR_BUS_DONE
