#!/bin/bash
DTS=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom
echo "=== Sony vol_down_n pinctrl 定义 ==="
grep -n -B3 -A20 "vol_down_n" $DTS/sm6350-sony-xperia-lena-pdx213.dts
echo "=== Sony dts include 行 ==="
head -12 $DTS/sm6350-sony-xperia-lena-pdx213.dts
echo SONy_VIEW_DONE
