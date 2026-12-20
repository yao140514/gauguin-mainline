#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== uptime/load ==="
uptime; cat /proc/loadavg
echo "=== input devices ==="
cat /proc/bus/input/devices | grep -E "^N: Name|^H: Handlers|^B: KEY" | head -40
echo "=== dmesg key/resin/gpio-keys ==="
dmesg | grep -iE "gpio-keys|resin|pwrkey|volume|pm8941|key_vol" | head -20
echo "=== 声卡 ==="
cat /proc/asound/cards | head -5
echo "=== modem / 网卡 ==="
mmcli -L 2>&1 | head -3
ip -br addr 2>/dev/null | grep -E "qmapmux|wlan0"
echo VERIFY_VOLKEYS_DONE
' 2>&1
echo "SCRIPT_RC=$?"
