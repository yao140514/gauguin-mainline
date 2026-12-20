#!/bin/bash
V=/home/yao14/gauguin/los24/techpack/audio/soc/swr-mstr-ctrl.c
K=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c
echo "=== vendor enable_bank_switch ==="
awk '/enable_bank_switch\(struct swr_mstr_ctrl/{f=1} f{print NR": "$0} f&&/^}/{exit}' $V | head -120
echo "=== vendor div2 refs ==="
grep -n "div2\|DIV2\|clk_div" $V | head -20
echo "=== mainline div2 refs ==="
grep -n "DIV2\|div2\|CLK_DIV\|clk_div" $K | head -30
echo "=== mainline sdw_bank_switch/sdw_transfer write SCP_FRAMECTRL ==="
grep -n "SCP_FRAMECTRL\|sdw_bank_switch\|sdw_fill_msg" /home/yao14/gauguin/linux-7.3.7/drivers/soundwire/stream.c | head -20
echo REFS_BANKSWITCH2_DONE
