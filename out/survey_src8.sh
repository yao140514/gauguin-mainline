#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
V=/home/yao14/gauguin/los24
echo "=== gauguin dts qupv3_id_1 / i2c10 ==="
sed -n '540,570p' "$K/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts"
echo "=== mainline nxp-nci Kconfig/Makefile ==="
cat "$K/drivers/nfc/nxp-nci/Makefile"
grep -n -E 'NFC' "$K/drivers/nfc/Kconfig" | head -30
grep -n -E 'NFC' "$K/net/nfc/Kconfig" | head -20
echo "=== mainline nxp-nci core probe nci version ==="
sed -n '130,200p' "$K/drivers/nfc/nxp-nci/core.c"
echo "=== vendor nq-nci probe clock part ==="
sed -n '1760,1800p' "$V/drivers/nfc/nq-nci.c"
echo "=== vendor nq-nci regulator/PM ==="
sed -n '760,800p' "$V/drivers/nfc/nq-nci.c"
echo "=== vendor fpc driver config in los24 build ==="
grep -rn 'FPR_FPC\|FINGERPRINT_GOODIX' "$V/arch/arm64/configs/" 2>/dev/null | head -10
cat "$V/drivers/misc/fpr_FingerprintCard/Makefile"
echo "=== mainline nxp-nci i2c set_mode / fw behavior ==="
sed -n '40,60p' "$K/drivers/nfc/nxp-nci/i2c.c"
grep -n -E 'NXP_NCI_MODE_COLD|firmware_name|nxp_nci_fw_download|NXP_NCI_MODE_FW' "$K/drivers/nfc/nxp-nci/core.c" "$K/drivers/nfc/nxp-nci/firmware.c" | head -20
echo "=== done ==="
