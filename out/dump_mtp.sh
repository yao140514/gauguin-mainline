#!/bin/sh
F=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm8250-mtp.dts
echo "############ sm8250-mtp.dts 含 audio 的行号 ############"
grep -n '&sound\|audio-routing\|wcd938x\|&swr\|&rxmacro\|&txmacro\|wcd938' $F | head -40
echo
echo "############ &sound 段 ############"
sed -n '/&sound {/,/^};/p' $F
echo
echo "############ wcd938x 节点 ############"
sed -n '/wcd938x: audio-codec {/,/};/p' $F
echo
echo "############ &swr1 / &swr2 段 ############"
sed -n '/&swr1 {/,/^};/p' $F
sed -n '/&swr2 {/,/^};/p' $F
echo
echo "############ &rxmacro / &txmacro 段 ############"
sed -n '/&rxmacro {/,/^};/p' $F
sed -n '/&txmacro {/,/^};/p' $F
