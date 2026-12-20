#!/bin/bash
OUT=/tmp/vendor_survey
echo "=== libgf_hal spi strings ==="
strings -n 3 "$OUT/libgf_hal.so" 2>/dev/null | grep -iE 'spi|/dev|ioctl|open' | sort -u | head -60
echo "=== fpc config symbol ==="
cat /home/yao14/gauguin/los24/drivers/misc/fpr_FingerprintCard/Kconfig
grep -rn -iE 'FPR_FINGERPRINT|FPC1020|FPC_TEE|FINGERPRINT' /home/yao14/gauguin/los24/arch/arm64/configs/vendor/xiaomi/gauguin.config
echo "=== nq-nci clk / probe / dev name ==="
grep -n -E 'clkreq|clk_src|dev_name|DEV_NAME|nq-nci|misc_register|device_create|cdev_add|probe\(|module_init|of_get_named_gpio|regulator|NFC_LDO' /home/yao14/gauguin/los24/drivers/nfc/nq-nci.c | head -80
echo "=== nq-nci tail ==="
sed -n '930,1080p' /home/yao14/gauguin/los24/drivers/nfc/nq-nci.c
echo "=== search dumps for device-tree hints ==="
grep -rIl -iE 'goodix_fp|nq-nci|fpc1020|spi@888000|spi@980000' /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01 --include='*.log' --include='*.txt' --include='*.md' 2>/dev/null | head -10
find /home/yao14/gauguin -maxdepth 3 -iname '*dtbo*' 2>/dev/null | head
echo "=== done ==="
