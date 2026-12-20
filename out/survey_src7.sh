#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
V=/home/yao14/gauguin/los24
echo "=== vendor NCI consts ==="
grep -n -E 'NCI_HEADER_LEN|NCI_PAYLOAD_IDX|MAX_BUFFER_SIZE|COLD_RESET_CMD_LEN|NFC_SET_PWR|NFC_ENABLE|NFCC_GET_INFO' "$V/drivers/nfc/nq-nci.h" | head -20
echo "=== nqx_clock_select call sites ==="
grep -n 'nqx_clock_select' "$V/drivers/nfc/nq-nci.c"
echo "=== nq-nci of_match / driver name ==="
sed -n '1915,1945p' "$V/drivers/nfc/nq-nci.c"
echo "=== mainline NCI hdr consts ==="
grep -rn -E 'NCI_CTRL_HDR_SIZE|NCI_HDR_SIZE' "$K/include/net/nfc/" "$K/drivers/nfc/nxp-nci/" | head -10
echo "=== mainline nxp-nci i2c probe tail (firmware name / gpio) ==="
sed -n '295,365p' "$K/drivers/nfc/nxp-nci/i2c.c"
echo "=== mainline nxp-nci firmware format ==="
sed -n '1,80p' "$K/drivers/nfc/nxp-nci/firmware.c"
echo "=== mainline whole-tree goodix/fpc files ==="
find "$K" -iname '*goodix*' -o -iname '*fpc*' | grep -vE '\.o$|\.cmd$|\.d$' | head -20
echo "=== mainline nxp-nci Kconfig deps ==="
grep -n -E 'config NFC|NFC_NCI|NFC_NXP' "$K/drivers/nfc/Kconfig" "$K/net/nfc/Kconfig" 2>/dev/null | head -20
echo "=== done ==="
