#!/bin/sh
echo "############ wcd937x.c 2640-2740 (master_channel_map 用途) ############"
sed -n '2640,2740p' /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo
echo "############ qcom.c 1230-1320 (sdw_stream_add_master 所在) ############"
sed -n '1230,1320p' /home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c
