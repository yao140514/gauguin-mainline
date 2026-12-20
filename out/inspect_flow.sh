#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7
echo "############ sdw.h 常量定义 ############"
grep -n "SDW_PORT_FLOW_MODE\|SDW_PORT_DATA_MODE\|SDW_SIMPLE_CH_PREP" $L/include/linux/soundwire/sdw.h
echo
echo "############ qcom.c 里 port enable / port params ops ############"
grep -n "qcom_swrm_port_params\|qcom_swrm_port_enable\|qcom_swrm_port_prep\|dpn_port_prep" -A28 $L/drivers/soundwire/qcom.c | sed -n '1,110p'
echo
echo "############ stream.c 里调用 dpn_port_prep / dpn_port_enable_ch 的地方 ############"
grep -n "dpn_port_prep\|dpn_port_enable_ch\|simple_ch_prep" $L/drivers/soundwire/stream.c
