#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== 0x100f6 来源 ==="
grep -rn "0x100f6\|100f6" sound/soc/qcom/ include/ 2>/dev/null | head -10
echo "=== lpass 驱动文件 ==="
ls sound/soc/codecs/ | grep -i "lpass" | head
ls sound/soc/qcom/ | grep -i q6 | head -20
echo "=== sm6350.dtsi 中 lpass 相关 ==="
grep -n "lpass\|q6afecc\|q6afedai\|q6asm\|q6routing\|swr\|macro" arch/arm64/boot/dts/qcom/sm6350.dtsi | head -40
echo "=== 当前 DTS 中 sound 相关段 ==="
grep -n "sound\|mm1-dai\|usb-dai\|q6" arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts | head -40
echo "=== 当前 DTS 行数 ==="
wc -l arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "=== sm6350.dtsi lpass 节点细节（若存在） ==="
sed -n "$(grep -n 'lpass_tlmm' arch/arm64/boot/dts/qcom/sm6350.dtsi | head -1 | cut -d: -f1),+30p" arch/arm64/boot/dts/qcom/sm6350.dtsi 2>/dev/null | head -40
echo AUDIO_SRC_PROBE_DONE
