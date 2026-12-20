#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c
echo "=== bank_switch references ==="
grep -n "bank_switch\|SWR_BANK\|bank" $K | head -40
echo "=== pre_bank_switch ==="
awk '/qcom_swrm_pre_bank_switch/{f=1} f{print NR": "$0} f&&/^}/{exit}' $K | head -80
echo "=== bank_switch ==="
awk '/qcom_swrm_bank_switch/{f=1} f{print NR": "$0} f&&/^}/{exit}' $K | head -80
echo "=== post_bank_switch ==="
awk '/qcom_swrm_post_bank_switch/{f=1} f{print NR": "$0} f&&/^}/{exit}' $K | head -40
echo REFS_QCOM_BANK_DONE
