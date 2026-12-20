#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
V=/home/yao14/gauguin/los24/techpack/audio
echo "=== mainline q6afe.c data_format refs ==="
grep -n "data_format\|UNPACKED\|PACKED" $K/sound/soc/qcom/qdsp6/q6afe.c | head -30
echo "=== mainline q6afe_cdc_dma_port_prepare ==="
awk '/q6afe_cdc_dma_port_prepare/{f=1} f{print NR": "$0} f&&/^}/{exit}' $K/sound/soc/qcom/qdsp6/q6afe.c | head -80
echo "=== mainline q6afe-dai cdc dma hw_params ==="
grep -n "cdc_dma\|data_format\|q6dma" $K/sound/soc/qcom/qdsp6/q6afe-dai.c | head -40
echo "=== vendor q6afe.c data_format refs ==="
grep -n "data_format" $V/dsp/q6afe.c | head -20
echo "=== vendor q6afe_cdc_dma_port_prepare ==="
awk '/q6afe_cdc_dma_port_prepare/{f=1} f{print NR": "$0} f&&/^}/{exit}' $V/dsp/q6afe.c | head -110
echo "=== mainline rxmacro hph_pwr_mode usage 2670-2700 ==="
sed -n '2670,2700p' $K/sound/soc/codecs/lpass-rx-macro.c
echo REFS_DATAFMT_DONE
