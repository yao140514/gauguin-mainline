#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== qcom.c register offsets ==="
sed -n '95,135p' $K/drivers/soundwire/qcom.c
echo "=== interrupt defs ==="
grep -n "SWRM_.*_MASK\|INTERRUPT_STATUS\|SWR_.*ERR\|irq_mask\|irq" $K/drivers/soundwire/qcom.c | head -40
echo "=== irq handler body ==="
grep -n -A60 "static irqreturn_t qcom_swrm_irq_handler" $K/drivers/soundwire/qcom.c | head -80
echo "=== 0x1100/0x1104 offsets ==="
grep -n "0x1100\|0x1104\|SWRM_OFFSET" $K/drivers/soundwire/qcom.c | head -20
echo "=== done ==="
