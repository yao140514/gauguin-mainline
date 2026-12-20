#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7
echo "############ master_channel_map 谁使用 ############"
grep -rn "master_channel_map" $L/sound/ $L/drivers/ --include=*.c --include=*.h | head -20
echo
echo "############ sdw_stream_add_master 调用者 ############"
grep -rn "sdw_stream_add_master" $L/sound/ $L/drivers/ --include=*.c | head -20
echo
echo "############ swr master DAI 驱动 ############"
ls $L/sound/soc/codecs/ | grep -i swr
grep -rln "swr.*dai\|swr_dai\|swrm.*dai" $L/sound/soc $L/drivers/soundwire 2>/dev/null | head -10
