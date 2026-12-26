#!/bin/bash
A=/home/yao14/gauguin/ack/android_kernel_xiaomi_gauguin-lineage-24.0
C=$A/techpack/audio/soc/swr-mstr-ctrl.c
H=$A/techpack/audio/soc/swrm_registers.h
K=/home/yao14/gauguin/linux-7.3.7
echo "=== vendor swrm_get_clk_div ==="
grep -n -A28 "static.*swrm_get_clk_div" $C | head -40
echo "=== vendor CLK_DIV_VALUE & MCP_FRAME_CTRL macros ==="
grep -n "CLK_DIV_VALUE\|MCP_FRAME_CTRL_BANK" $H | head -14
echo "=== vendor swrm_get_ssp_period ==="
grep -n -A25 "static.*swrm_get_ssp_period" $C | head -32
echo "=== mainline CLK_DIV / MCP_FRAME_CTRL / BUS_CTRL ==="
grep -n "CLK_DIV\|MCP_FRAME_CTRL\|MCP_BUS_CTRL\|BUS_CLK_START\|bus_clk" $K/drivers/soundwire/qcom.c | head -25
echo "=== done ==="
