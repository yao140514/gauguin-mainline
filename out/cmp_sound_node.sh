#!/bin/sh
G=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
R=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm8250-mtp.dtsi
echo "############ 我们的 &sound 节点 ############"
sed -n '/&sound {/,/^};/p' $G
echo
echo "############ sm8250-mtp &sound 节点 ############"
sed -n '/&sound {/,/^};/p' $R
