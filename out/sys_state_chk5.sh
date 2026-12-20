#!/bin/sh
echo "=== mounts persist/vendor ==="; mount | grep -iE "persist|vendor|mount" | head -20
echo "=== /mnt/vendor ==="; ls -la /mnt/vendor/ 2>&1 | head -15
echo "=== persist tree ==="; ls -la /mnt/vendor/persist/ 2>&1 | head -20; ls -la /mnt/vendor/persist/sensors/ 2>&1 | head -20
echo "=== fstab ==="; cat /etc/fstab 2>&1 | head -20
echo "=== failure units ==="; systemctl --failed --no-pager 2>&1 | head -20
echo "=== find registry ==="; find /mnt /var /usr /opt -maxdepth 6 -type d -name "registry" 2>/dev/null | head -10
echo "=== find sensors dirs ==="; find / -maxdepth 5 -type d -name "sensors" 2>/dev/null | head -10
echo "=== persist partition ==="; ls -l /dev/disk/by-partlabel/ | grep -iE "persist|super|userdata" | head
echo DONE5
