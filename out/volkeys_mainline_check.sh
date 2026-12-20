#!/bin/bash
# 对比主线 sm6350.dtsi 的 pm6350 节点与下游 pm6350.dtsi 的 pon/resin 定义
DTS=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom
echo "=== 主线 sm6350.dtsi 中 pm6350/pon/pwrkey/resin ==="
grep -n "pm6350\|pon@\|pwrkey\|resin\|pon_" $DTS/sm6350.dtsi | head -40
echo "=== 主线 pm6350 节点全文（如存在）==="
grep -n "pm6350:" $DTS/sm6350.dtsi
L=$(grep -n "pm6350:" $DTS/sm6350.dtsi | head -1 | cut -d: -f1)
if [ -n "$L" ]; then sed -n "$((L-3)),$((L+80))p" $DTS/sm6350.dtsi; fi
echo "=== 下游 pm6350.dtsi pon 部分 ==="
python3 - <<'EOF'
import zipfile
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/arch/arm64/boot/dts/vendor/qcom/'
data = z.read(base + 'pm6350.dtsi').decode('utf-8', errors='replace')
lines = data.splitlines()
print("lines:", len(lines))
for i, l in enumerate(lines, 1):
    if 'pon' in l.lower() or 'resin' in l.lower() or 'pwrkey' in l.lower():
        print(f"{i}: {l}")
print("=== 下游 gauguin dtsi 中 pon/resin 引用 ===")
g = z.read(base + 'gauguin-sm6350.dtsi').decode('utf-8', errors='replace')
for i, l in enumerate(g.splitlines(), 1):
    if 'pon' in l.lower() or 'resin' in l.lower():
        print(f"{i}: {l}")
EOF
echo MAINLINE_VOLCHECK_DONE
