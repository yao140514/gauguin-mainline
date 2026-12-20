#!/bin/bash
# 配置耳机(HPH)路径: rxmacro 左/右 + wcd937x RX1/RX2 + HPHL/HPHR RDAC
# rxmacro 左声道(已在): RX0 -> INT0 -> DEM -> HPHL_OUT
# rxmacro 右声道: RX1 -> INT1 -> DEM -> HPHR_OUT
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1' >/dev/null
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX INT1 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_RX0 Mix Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_RX1 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_RX1 Mix Digital Volume' 84 >/dev/null

# WCD937x 耳机路径
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL_COMP Switch' 0 >/dev/null
amixer -c 0 cset name='HPHR_COMP Switch' 0 >/dev/null
amixer -c 0 cset name='HPHL_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Volume' 20 >/dev/null
amixer -c 0 cset name='HPHR Volume' 20 >/dev/null
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_HIFI' >/dev/null
amixer -c 0 cset name='RDAC3_MUX' 'RX1' >/dev/null
amixer -c 0 cset name='EAR_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='RX_EAR Mode Switch' 1 >/dev/null

# FE -> BE 路由
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null

echo "=== verify ==="
for c in "RX_MACRO RX0 MUX" "RX_MACRO RX1 MUX" "RX INT0_1 MIX1 INP0" "RX INT1_1 MIX1 INP0" "RX INT1 DEM MUX" "HPHL_RDAC Switch" "HPHR_RDAC Switch" "HPHL Volume" "HPHR Volume" "HPHL Switch" "HPHR Switch" "RX HPH Mode" "RX_RX0 Digital Volume" "RX_RX1 Digital Volume"; do
  printf "%-28s %s\n" "$c" "$(amixer -c 0 cget name="$c" 2>/dev/null | grep -oE 'values=.*' | tail -1)"
done
