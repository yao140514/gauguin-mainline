#!/bin/bash
echo "=== uname / uptime ==="
uname -a; uptime
echo "=== stop pyhttp ==="
systemctl stop pyhttp 2>/dev/null; pkill -f '[p]yhttp_dev.py' 2>/dev/null; echo stopped
echo "=== sizes ==="
ls -la /root/los-boot.img /root/los-dtbo.img
B=/dev/disk/by-partlabel/boot
D=/dev/disk/by-partlabel/dtbo
ls -la $B $D
echo "=== write boot ==="
dd if=/root/los-boot.img of=$B bs=4M conv=fsync 2>&1 | tail -1
echo "=== write dtbo ==="
dd if=/root/los-dtbo.img of=$D bs=4M conv=fsync 2>&1 | tail -1
sync
echo "=== verify ==="
BSZ=$(stat -c %s /root/los-boot.img)
DSZ=$(stat -c %s /root/los-dtbo.img)
cmp -n $BSZ /root/los-boot.img $B && echo BOOT_VERIFY_OK || echo BOOT_VERIFY_FAIL
cmp -n $DSZ /root/los-dtbo.img $D && echo DTBO_VERIFY_OK || echo DTBO_VERIFY_FAIL
echo "sha boot readback: $(dd if=$B bs=4M count=32 2>/dev/null | sha256sum)"
echo FLASH_LOS_PARTS_DONE
