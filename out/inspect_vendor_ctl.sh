#!/bin/sh
V=/home/yao14/gauguin/src/techpack/audio/asoc/msm-dai-q6-v2.c
echo "############ vendor 里所有 CDC_DMA 相关控件名 ############"
grep -n '"WCD_CDC_DMA\|"RX_CDC_DMA\|"TX_CDC_DMA\|"WSA_CDC_DMA' $V | head -40
echo
echo "############ 'Channels' 控件实现 ############"
grep -n 'Channels' $V | head -20
echo
echo "############ mixer_paths 中是否用到 Format / Channels ############"
grep -n "CDC_DMA.*Format\|CDC_DMA.*Channels\|CDC_DMA.*SampleRate\|CDC_DMA.*BitWidth" /home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml | head -20
