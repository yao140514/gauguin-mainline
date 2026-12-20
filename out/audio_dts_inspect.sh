#!/bin/bash
T=/home/yao14/gauguin/tmp
D=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "=== 行数 ==="
wc -l "$D" $T/gauguin-full-v4.dts $T/gauguin-variant-b.dts 2>/dev/null
echo "=== 当前 DTS 与 full-v4 前 740 行差异 ==="
diff <(head -740 $T/gauguin-full-v4.dts) "$D" | head -20
echo "=== variant-b 与 full-v4 的差异摘要 ==="
diff $T/gauguin-full-v4.dts $T/gauguin-variant-b.dts | grep "^[<>]" | head -40
echo "=== variant-b 中的节点 ==="
grep -n "wcd9370\|wcd-playback\|wcd-capture\|vamacro\|rxmacro\|txmacro\|swr1\|swr2\|qcom,dmic-sample-rate\|mbhc" $T/gauguin-variant-b.dts | head -30
echo "=== 当前树 .config 声音相关 ==="
grep -E "SND_SOC_(WCD937X|LPASS_VA_MACRO|LPASS_RX_MACRO|LPASS_TX_MACRO|SM8250)=|SOUNDWIRE=|SOUNDWIRE_QCOM=|PINCTRL_LPASS_LPI=|PINCTRL_SM6350_LPASS_LPI=" /home/yao14/gauguin/linux-7.3.7/.config
echo AUDIO_DTS_INSPECT_DONE
