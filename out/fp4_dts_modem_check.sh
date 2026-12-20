#!/bin/bash
# 对比 SM7225 Fairphone 4（同 SoC，modem 在 pmOS 可用）的 DTS modem/ipa 配置
DTS=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom
ls -la $DTS/sm7225-fairphone-fp4*.dts $DTS/sm7225-xiaomi-gauguin.dts 2>&1
echo "=== FP4 DTS 中 modem/ipa/qrtr/rmnet 相关行 ==="
grep -nE "modem|mpss|ipa|qrtr|rmnet|remoteproc|mba|glink" $DTS/sm7225-fairphone-fp4.dts 2>/dev/null | head -40
echo "=== gauguin DTS 中相同关键词 ==="
grep -nE "modem|mpss|ipa|qrtr|rmnet|remoteproc|mba|glink" $DTS/sm7225-xiaomi-gauguin.dts 2>/dev/null | head -40
echo "=== sm7225/sm6350 dtsi 中 modem 相关节点（片段）==="
grep -nE "modem|mpss|ipa|qrtr|rmnet|remoteproc" $DTS/sm6350.dtsi 2>/dev/null | head -40
echo "=== fixed 文件列表（FP4 是否还有追加 patch 文件）==="
ls $DTS/sm7225* 2>/dev/null
echo DTS_CHECK_DONE
