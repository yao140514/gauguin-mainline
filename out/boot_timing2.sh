#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== WiFi 关联/拿 IP 时间点 ==="
journalctl -b -o short-iso --no-pager 2>/dev/null | grep -E "wlan0" | grep -iE "associated|dhcp4|state change|activated|bound|config file" | head -20
echo "=== ModemManager 连接时间点 ==="
journalctl -b -o short-iso --no-pager 2>/dev/null | grep -E "ModemManager" | grep -E "state changed|simple connect state \(10|registered|connected" | head -20
echo "=== dmesg wlan / ath10k ==="
dmesg | grep -iE "ath10k|wlan0" | tail -8
echo BOOT_TIMING2_DONE
' 2>&1
echo "SCRIPT_RC=$?"
