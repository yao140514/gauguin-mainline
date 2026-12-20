#!/bin/sh
M=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "############ mainline 840-900 (enable_rx1/2/3) ############"
sed -n '840,900p' $M
echo
echo "############ mainline: register_port / port_config / ch_info 相关 ############"
grep -n "register_port\|port_config\|ch_info\|unregister_port" $M | head -40
echo
echo "############ mainline wcd937x-sdw.c: register_port 实现 ############"
grep -n "register_port" -A30 /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x-sdw.c | head -60
