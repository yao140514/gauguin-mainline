#!/bin/sh
F=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/qcm6490-idp.dts
echo "############ 175-235 codec 节点 ############"
sed -n '170,240p' $F
echo
echo "############ 615-640 macros ############"
sed -n '615,645p' $F
echo
echo "############ 845-1010 sound + swr ############"
sed -n '845,1020p' $F
