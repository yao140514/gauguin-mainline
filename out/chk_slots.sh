#!/bin/sh
echo "=== cmdline slot ==="
cat /proc/cmdline | tr ' ' '\n' | grep -iE 'slot|androidboot'
echo "=== by-name boot/dtbo/misc ==="
ls -la /dev/block/by-name/ 2>/dev/null | grep -iE 'boot|dtbo|misc|super|vendor_boot|vbmeta' | head -30
echo "=== block sizes ==="
for p in boot_a boot_b dtbo_a dtbo_b vendor_boot_a vendor_boot_b misc; do
	[ -e /dev/block/by-name/$p ] && echo "$p $(blockdev --getsize64 /dev/block/by-name/$p 2>/dev/null)"
done
echo "=== boot_a/boot_b magic ==="
for p in boot_a boot_b; do
	echo "--- $p"
	dd if=/dev/block/by-name/$p bs=16 count=1 2>/dev/null | od -An -tx1
	dd if=/dev/block/by-name/$p bs=1 skip=0 count=4096 2>/dev/null | strings | head -8
done
echo DONE
