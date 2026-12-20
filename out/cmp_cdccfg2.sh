#!/bin/sh
echo "############ mainline struct 520-560 ############"
sed -n '520,560p' /home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6afe.c
echo
echo "############ vendor struct 4990-5060 ############"
sed -n '4990,5060p' /home/yao14/gauguin/src/techpack/audio/include/dsp/apr_audio-v2.h
echo
echo "############ mainline union afe_port_config 615-640 ############"
sed -n '615,640p' /home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6afe.c
