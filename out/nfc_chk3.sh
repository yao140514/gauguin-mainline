#!/bin/sh
echo "=== rfkill ==="
rfkill list 2>/dev/null | head -20
cat /sys/class/nfc/nfc0/rfkill1/state 2>/dev/null
echo "=== net ==="
ping -c 1 -W 2 1.1.1.1 2>&1 | tail -1
echo "=== apt neard ==="
apt-cache policy neard 2>&1 | head -5
echo "=== installed nfc pkgs ==="
dpkg -l 2>/dev/null | grep -iE 'neard|nfc' | head
echo "=== python ==="
python3 -c "import socket; print([x for x in dir(socket) if 'NFC' in x])" 2>&1 | head -2
echo "=== DONE ==="
