#!/bin/bash
set -e
# vendor partition: target_data=0x23bc00 sectors, num=0x273518 sectors (512B)
SKIP=$((0x23bc00 * 512))
CNT=$((0x273518 * 512))
echo "skip=$SKIP count=$CNT size=$((CNT / 1024 / 1024))MB"
OUT=/home/yao14/gauguin/tmp/vendor-gauguin.img
time ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 \
  "dd if=/dev/sda33 bs=4M iflag=skip_bytes,count_bytes skip=$SKIP count=$CNT status=none" > "$OUT"
ls -la "$OUT"
echo "=== 文件系统类型 ==="
file "$OUT" 2>/dev/null || true
blkid "$OUT" 2>/dev/null || true
dd if="$OUT" bs=4096 count=1 status=none | xxd -l 64
echo "=== WSL 工具 ==="
which debugfs fsck.erofs 7z 2>/dev/null || true
echo EXTRACT_VENDOR_DONE
