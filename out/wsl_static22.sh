#!/bin/bash
A=/home/yao14/gauguin/ack/android_kernel_xiaomi_gauguin-lineage-24.0/techpack/audio/soc
F=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c
H=$A/swrm_registers.h
echo "=== vendor DP macros (HCTRL / PORT_CTRL / BLOCK_CTRL) ==="
grep -n "define SWRM_DPn\|define SWRM_DP_PORT_CTRL\|define SWRM_DP_PORT_HCTRL\|define SWRM_DP_BLOCK_CTRL_1\|SWRM_BASE_ADDRESS" $H | head -30
echo "=== mainline offsets for DP ==="
grep -n "SWRM_OFFSET_DP_PORT_CTRL_BANK\]\|SWRM_OFFSET_DP_PORT_HCTRL_BANK\]\|SWRM_OFFSET_DP_BLOCK_CTRL_1\]\|SWRM_OFFSET_DP_SAMPLECTRL" $F | head -12
echo "=== mainline layout heads (which tables exist) ==="
grep -n "swrm_v1_3_data\|swrm_v1_5_1_data\|swrm_v1_5_data\|layout =" $F | head -12
echo "=== done ==="
