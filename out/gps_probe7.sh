#!/bin/sh
# GPS 探测 7：status 46 含义、persist 内容、modem 固件 gnss 字符串
echo "=== libqmi loc header find ==="
find /usr/include -iname "*loc*" 2>/dev/null | head
grep -rn "GENERAL_ERROR\|= 46\|46," /usr/include/libqmi-glib/generated/*.h 2>/dev/null | grep -iE "loc|46" | head -20
echo "=== QmiLocStatus enum in gi ==="
python3 - <<'EOF'
import gi
gi.require_version('Qmi','1.0')
from gi.repository import Qmi
for n in dir(Qmi):
    if 'Loc' in n and 'Status' in n:
        print(n, getattr(Qmi, n).__enum_values__)
EOF
echo "=== firmware listing ==="
ls -l /lib/firmware/qcom/ | grep -iE "modem|gnss|mba|loc" | head -30
echo "=== gnss strings in modem fw ==="
for f in /lib/firmware/qcom/modem.mdt /lib/firmware/qcom/modem.b00 /lib/firmware/qcom/modem.b01; do
  [ -f "$f" ] && echo "$f: $(grep -a -i -c 'gnss' $f 2>/dev/null)"
done
echo "=== persist mount (ro) ==="
mkdir -p /mnt/persist
mount -o ro /dev/disk/by-partlabel/persist /mnt/persist 2>&1
ls -la /mnt/persist 2>&1 | head -40
ls -la /mnt/persist/gnss 2>&1 | head -20
ls -la /mnt/persist/gnss/* 2>&1 | head -20
echo "=== mount result ==="
mount | grep persist
umount /mnt/persist 2>&1
echo "=== DONE ==="
