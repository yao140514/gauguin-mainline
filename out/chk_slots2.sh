#!/bin/sh
for d in /sys/class/block/sd*; do
	dev=$(basename "$d")
	name=$(sed -n 's/^PARTNAME=//p' "$d/uevent" 2>/dev/null)
	[ -n "$name" ] && echo "$dev $name sectors=$(cat /sys/class/block/$dev/size 2>/dev/null)"
done | grep -iE 'boot|dtbo|misc|super|vbmeta'
echo "=== /dev/block ==="
ls /dev/block/ 2>/dev/null | head -10
echo "=== read boot_a/b head ==="
for p in boot_a boot_b; do
	for base in /dev/sda /dev/block/sda; do :; done
done
echo DONE
