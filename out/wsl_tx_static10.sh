#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== qcom.c hstart/hstop/word_length usage ==="
grep -n "hstart\|hstop\|word_length\|SWRTP\|HCTRL\|hctrl" $K/drivers/soundwire/qcom.c | head -40
echo "=== port params func ==="
grep -n "qcom_swrm_port_params\|port_params\|swrm_port_config\|qcom_swrm_pcmd" $K/drivers/soundwire/qcom.c | head -20
echo "=== done ==="
