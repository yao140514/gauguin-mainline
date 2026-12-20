#!/bin/bash
OUT=/tmp/vendor_survey
echo "=== fp_goodix.so all strings ==="
strings -n 4 "$OUT/fp_goodix.so" | grep -vE '^_Z|^GCC|^\.symtab|^\.strtab|^\.dynstr' | head -80
echo "=== vendor nq-nci read/write framing ==="
sed -n '150,330p' /home/yao14/gauguin/los24/drivers/nfc/nq-nci.c
echo "=== vendor nq-nci probe & clock ==="
sed -n '1509,1560p' /home/yao14/gauguin/los24/drivers/nfc/nq-nci.c
sed -n '1630,1700p' /home/yao14/gauguin/los24/drivers/nfc/nq-nci.c
echo "=== vendor nq-nci SN100 fw gpio ==="
sed -n '890,930p' /home/yao14/gauguin/los24/drivers/nfc/nq-nci.c
echo "=== mainline nxp-nci hdr size ==="
grep -rn -E 'NCI_CTRL_HDR_SIZE|NCI_HDR_SIZE|NXP_NCI_FW_HDR_LEN|NCI_PAYLOAD' /home/yao14/gauguin/linux-7.3.7/drivers/nfc/nxp-nci/ /home/yao14/gauguin/linux-7.3.7/include/net/nfc/nci*.h /home/yao14/gauguin/linux-7.3.7/include/net/nfc/nci_core.h 2>/dev/null | head -20
echo "=== mainline nxp-nci core.c probe ==="
sed -n '120,200p' /home/yao14/gauguin/linux-7.3.7/drivers/nfc/nxp-nci/core.c
echo "=== done ==="
