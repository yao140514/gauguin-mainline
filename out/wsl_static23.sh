#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c
A=/home/yao14/gauguin/ack/android_kernel_xiaomi_gauguin-lineage-24.0/techpack/audio/soc
echo "=== mainline PCM port / CLK_DIV ==="
grep -n 'PCM_PORT\|0x1054\|PCM_OUT\|pcm_port\|CLK_DIV' $F | head -20
echo "=== vendor copy_data_port_config ==="
grep -n "data_port_config\|datapath_control" $A/swr-mstr-ctrl.c | head -12
grep -n -A45 "swrm_copy_data_port_config" $A/swr-mstr-ctrl.c | head -70
echo "=== done ==="
